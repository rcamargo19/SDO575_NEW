import { LightningElement, api, track } from 'lwc';

export default class GithubDevOpsDashboard extends LightningElement {
    @api agentId;
    @track isPanelOpen    = false;
    @track selectedOwner  = '';
    @track selectedRepo   = '';
    @track selectedBranch = '';
    @track _panelMounted  = false;

    togglePanel() {
        this.isPanelOpen = !this.isPanelOpen;
        if (this.isPanelOpen) this._panelMounted = true;
    }

    handleRepoSelect(event) {
        this.selectedOwner  = event.detail.owner;
        this.selectedRepo   = event.detail.repo;
        this.selectedBranch = '';
        this.isPanelOpen    = false;
        this._panelMounted  = false;
    }

    handleBranchSelect(event) {
        this.selectedBranch = event.detail.branch;
        this.isPanelOpen    = false;
        this._panelMounted  = false;
    }

    get isFabDisabled() {
        return !this.selectedRepo;
    }

    get fabTitle() {
        return this.selectedRepo
            ? 'DevOps Agent — ' + this.selectedOwner + '/' + this.selectedRepo
            : 'Select a repository first';
    }

    get panelWrapperClass() {
        return this.isPanelOpen ? 'panel-wrapper' : 'panel-wrapper panel-wrapper--hidden';
    }
}
