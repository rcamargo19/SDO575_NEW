import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getActions from '@salesforce/apex/ContractActionsController.getActions';

const ROW_ACTIONS = [
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
];

const COLUMNS = [
    { label: 'Action ID', fieldName: 'Name', type: 'text', initialWidth: 120 },
    { label: 'Action Description', fieldName: 'Action_Description__c', type: 'text', wrapText: true },
    { label: 'Due Date', fieldName: 'Due_Date__c', type: 'date-local', initialWidth: 140 },
    { type: 'action', typeAttributes: { rowActions: ROW_ACTIONS } }
];

export default class ContractActions extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    actions = [];
    error;
    isLoading = true;

    isFormOpen = false;
    isDeleteOpen = false;
    isSaving = false;
    selectedId;

    _wiredResult;

    @wire(getActions, { contractId: '$recordId' })
    wiredActions(result) {
        this._wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.actions = data;
            this.error = undefined;
        } else if (error) {
            this.actions = [];
            this.error = error?.body?.message || 'Unable to load contract actions.';
        }
        this.isLoading = false;
    }

    get hasActions() {
        return this.actions.length > 0;
    }

    get formTitle() {
        return this.selectedId ? 'Edit Contract Action' : 'New Contract Action';
    }

    handleNew() {
        this.selectedId = undefined;
        this.isFormOpen = true;
    }

    handleRowAction(event) {
        this.selectedId = event.detail.row.Id;
        if (event.detail.action.name === 'edit') {
            this.isFormOpen = true;
        } else if (event.detail.action.name === 'delete') {
            this.isDeleteOpen = true;
        }
    }

    handleCancel() {
        this.isFormOpen = false;
        this.isDeleteOpen = false;
        this.isSaving = false;
        this.selectedId = undefined;
    }

    handleSubmit() {
        this.isSaving = true;
    }

    async handleSuccess() {
        const wasEdit = Boolean(this.selectedId);
        this.handleCancel();
        this.toast('Success', wasEdit ? 'Contract action updated.' : 'Contract action created.', 'success');
        await refreshApex(this._wiredResult);
    }

    handleError() {
        this.isSaving = false;
    }

    async handleConfirmDelete() {
        this.isSaving = true;
        try {
            await deleteRecord(this.selectedId);
            this.handleCancel();
            this.toast('Success', 'Contract action deleted.', 'success');
            await refreshApex(this._wiredResult);
        } catch (e) {
            this.isSaving = false;
            this.toast('Error deleting contract action', e?.body?.message || 'Unknown error', 'error');
        }
    }

    handleKeydown(event) {
        if (event.key === 'Escape') {
            this.handleCancel();
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
