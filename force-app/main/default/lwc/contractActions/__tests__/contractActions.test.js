import { createElement } from 'lwc';
import ContractActions from 'c/contractActions';
import getActions from '@salesforce/apex/ContractActionsController.getActions';
import { deleteRecord } from 'lightning/uiRecordApi';

jest.mock(
    '@salesforce/apex/ContractActionsController.getActions',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

jest.mock('@salesforce/apex', () => ({ refreshApex: jest.fn(() => Promise.resolve()) }), { virtual: true });

const ACTIONS = [
    { Id: 'a01000000000001', Name: 'CA-0001', Action_Description__c: 'Renew', Due_Date__c: '2026-12-31' }
];

const flushPromises = () => new Promise((resolve) => setTimeout(resolve, 0));

function setup() {
    const element = createElement('c-contract-actions', { is: ContractActions });
    element.recordId = '800000000000001';
    document.body.appendChild(element);
    return element;
}

function buttonByLabel(element, label) {
    return [...element.shadowRoot.querySelectorAll('lightning-button')].find((b) => b.label === label);
}

describe('c-contract-actions', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('shows the empty message when there are no actions', async () => {
        const element = setup();
        getActions.emit([]);
        await flushPromises();
        expect(element.shadowRoot.querySelector('lightning-datatable')).toBeNull();
        expect(element.shadowRoot.textContent).toContain('No contract actions yet');
    });

    it('renders a datatable with the returned actions', async () => {
        const element = setup();
        getActions.emit(ACTIONS);
        await flushPromises();
        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table.data).toEqual(ACTIONS);
        expect(table.columns.map((c) => c.label)).toEqual(['Action ID', 'Action Description', 'Due Date', undefined]);
    });

    it('shows an error message when the wire fails', async () => {
        const element = setup();
        getActions.error({ body: { message: 'No access' }, ok: false, status: 400, statusText: 'Bad' });
        await flushPromises();
        expect(element.shadowRoot.querySelector('[role="alert"]').textContent).toBe('No access');
    });

    it('opens the form when New is clicked and closes it on Cancel', async () => {
        const element = setup();
        getActions.emit([]);
        await flushPromises();
        buttonByLabel(element, 'New').click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('lightning-record-edit-form')).not.toBeNull();

        buttonByLabel(element, 'Cancel').click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('lightning-record-edit-form')).toBeNull();
    });

    it('asks for confirmation before deleting and deletes the selected record', async () => {
        const element = setup();
        getActions.emit(ACTIONS);
        await flushPromises();
        element.shadowRoot
            .querySelector('lightning-datatable')
            .dispatchEvent(new CustomEvent('rowaction', { detail: { action: { name: 'delete' }, row: ACTIONS[0] } }));
        await flushPromises();
        expect(deleteRecord).not.toHaveBeenCalled();

        buttonByLabel(element, 'Delete').click();
        await flushPromises();
        expect(deleteRecord).toHaveBeenCalledWith('a01000000000001');
    });
});
