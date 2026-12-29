import { LightningElement, wire } from 'lwc';
import getMessages from '@salesforce/apex/Test1MessagesController.getMessages';

export default class Test1Messages extends LightningElement {
    messages = [];
    errorMessage;
    loaded = false;

    @wire(getMessages)
    wiredMessages({ data, error }) {
        if (data) {
            this.messages = data;
            this.errorMessage = undefined;
            this.loaded = true;
        } else if (error) {
            this.messages = [];
            this.errorMessage = error.body?.message || 'Unable to load messages.';
            this.loaded = true;
        }
    }

    get hasMessages() {
        return this.messages.length > 0;
    }

    get hasError() {
        return Boolean(this.errorMessage);
    }
}
