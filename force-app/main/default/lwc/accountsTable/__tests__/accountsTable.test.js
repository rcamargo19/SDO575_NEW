import { createElement } from 'lwc';
import AccountsTable from 'c/accountsTable';
import getAccounts from '@salesforce/apex/AccountsTableController.getAccounts';

jest.mock(
    '@salesforce/apex/AccountsTableController.getAccounts',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

const flushPromises = () => Promise.resolve();

describe('c-accounts-table', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    const setup = () => {
        const element = createElement('c-accounts-table', { is: AccountsTable });
        document.body.appendChild(element);
        return element;
    };

    it('passes rows and the four columns to the datatable', async () => {
        const element = setup();
        getAccounts.emit([
            { id: '001000000000001', name: 'Acme', isActive: true, billingAddress: 'Austin, TX', newField1: 'x' }
        ]);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table).not.toBeNull();
        expect(table.data).toHaveLength(1);
        expect(table.columns.map((c) => c.fieldName)).toEqual(['name', 'isActive', 'billingAddress', 'newField1']);
    });

    it('shows the empty state when there are no accounts', async () => {
        const element = setup();
        getAccounts.emit([]);
        await flushPromises();

        expect(element.shadowRoot.querySelector('lightning-datatable')).toBeNull();
        expect(element.shadowRoot.textContent).toContain('No accounts found.');
    });

    it('shows the error message on failure', async () => {
        const element = setup();
        getAccounts.error({ body: { message: 'Boom' } });
        await flushPromises();

        expect(element.shadowRoot.querySelector('.slds-text-color_error').textContent).toBe('Boom');
    });
});
