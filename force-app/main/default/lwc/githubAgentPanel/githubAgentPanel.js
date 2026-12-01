import { LightningElement, api, track } from 'lwc';
import createSession from '@salesforce/apex/AgentforceExternalController.createSession';
import sendMessage  from '@salesforce/apex/AgentforceExternalController.sendMessage';
import endSession   from '@salesforce/apex/AgentforceExternalController.endSession';

export default class GithubAgentPanel extends LightningElement {
    @api agentId;

    @track messages  = [];
    @track isWaiting = false;
    @track inputText = '';

    sessionId      = null;
    sequenceId     = 0;

    get hasMessages() {
        return this.messages.length > 0;
    }

    get isSendDisabled() {
        return this.isWaiting || !this.inputText.trim();
    }

    connectedCallback() {
        this._startSession();
    }

    async _startSession() {
        try {
            this.sessionId = await createSession({ agentId: this.agentId });
        } catch (err) {
            this._appendMessage('agent', 'Could not connect to agent: ' + this._errorText(err));
        }
    }

    async handleSend() {
        if (this.isSendDisabled) return;

        const text = this.inputText.trim();
        this.inputText = '';
        this._appendMessage('user', text);
        this.isWaiting = true;
        this.sequenceId += 1;

        try {
            const response = await sendMessage({
                sessionId:   this.sessionId,
                userMessage: text,
                sequenceId:  this.sequenceId
            });
            this._appendMessage('agent', response || '(no response)');
        } catch (err) {
            this._appendMessage('agent', 'Error: ' + this._errorText(err));
        } finally {
            this.isWaiting = false;
            this._scrollToBottom();
        }
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            this.handleSend();
        }
    }

    handleInput(event) {
        this.inputText = event.target.value;
    }

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
        if (this.sessionId) {
            endSession({ sessionId: this.sessionId }).catch(() => {});
        }
        this.messages    = [];
        this.sessionId   = null;
        this.sequenceId  = 0;
        this.isWaiting   = false;
        this.inputText   = '';
    }

    _appendMessage(role, text) {
        this.messages = [
            ...this.messages,
            { id: Date.now() + Math.random(), text, cssClass: 'msg ' + role }
        ];
        this._scrollToBottom();
    }

    _scrollToBottom() {
        const container = this.refs.messageContainer;
        if (container) {
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => { container.scrollTop = container.scrollHeight; }, 0);
        }
    }

    _errorText(err) {
        return (err && err.body && err.body.message) ? err.body.message : String(err);
    }
}
