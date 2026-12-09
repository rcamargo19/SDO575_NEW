import { LightningElement, wire } from 'lwc';
import getAccounts from '@salesforce/apex/AccountsTableController.getAccounts';

const COLUMNS = [
    { label: 'Name', fieldName: 'name', type: 'text' },
    { label: 'Active', fieldName: 'isActive', type: 'boolean' },
    { label: 'Billing Address', fieldName: 'billingAddress', type: 'text' },
    { label: 'New Field 1', fieldName: 'newField1', type: 'text' }
];

export default class AccountsTable extends LightningElement {
    columns = COLUMNS;
    rows = [];
    errorMessage;
    loaded = false;

    @wire(getAccounts)
    wiredAccounts({ data, error }) {
        if (data) {
            this.rows = data;
            this.errorMessage = undefined;
            this.loaded = true;
        } else if (error) {
            this.rows = [];
            this.errorMessage = error.body?.message || 'Unable to load accounts.';
            this.loaded = true;
        }
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    get hasError() {
        return Boolean(this.errorMessage);
    }
}
