import { createElement } from 'lwc';
import Test1Messages from 'c/test1Messages';
import getMessages from '@salesforce/apex/Test1MessagesController.getMessages';

jest.mock(
    '@salesforce/apex/Test1MessagesController.getMessages',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

const flushPromises = () => Promise.resolve();

describe('c-test1-messages', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    function setup() {
        const element = createElement('c-test1-messages', { is: Test1Messages });
        document.body.appendChild(element);
        return element;
    }

    it('renders each message', async () => {
        const element = setup();
        getMessages.emit([
            { name: 'msg1', label: 'msg1', msg: 'Hello' },
            { name: 'msg2', label: 'msg2', msg: 'World' }
        ]);
        await flushPromises();

        const items = [...element.shadowRoot.querySelectorAll('li')].map((li) => li.textContent);
        expect(items).toEqual(['Hello', 'World']);
    });

    it('shows empty state when there are no records', async () => {
        const element = setup();
        getMessages.emit([]);
        await flushPromises();

        expect(element.shadowRoot.querySelectorAll('li').length).toBe(0);
        expect(element.shadowRoot.textContent).toContain('No messages found.');
    });

    it('shows the error message on failure', async () => {
        const element = setup();
        getMessages.error({ body: { message: 'Boom' } });
        await flushPromises();

        expect(element.shadowRoot.querySelector('.slds-text-color_error').textContent).toBe('Boom');
    });
});
