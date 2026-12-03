import { LightningElement, api, track } from 'lwc';

export default class GithubDevOpsDashboard extends LightningElement {
    @api agentId;
    @track isPanelOpen = false;

    togglePanel() {
        this.isPanelOpen = !this.isPanelOpen;
    }
}
