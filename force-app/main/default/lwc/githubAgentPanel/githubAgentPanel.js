import { LightningElement, api, track } from 'lwc';
import createSession from '@salesforce/apex/AgentforceExternalController.createSession';
import sendMessage  from '@salesforce/apex/AgentforceExternalController.sendMessage';
import endSession   from '@salesforce/apex/AgentforceExternalController.endSession';

function mdToHtml(text) {
    if (!text) return '';
    return text
        // headings
        .replace(/^### (.+)$/gm, '<h3>$1</h3>')
        .replace(/^## (.+)$/gm,  '<h2>$1</h2>')
        .replace(/^# (.+)$/gm,   '<h1>$1</h1>')
        // bold
        .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
        // inline code
        .replace(/`([^`]+)`/g, '<code>$1</code>')
        // links  [text](url)
        .replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" target="_blank">$1</a>')
        // horizontal rule
        .replace(/^---$/gm, '<hr>')
        // bullet list items
        .replace(/^- (.+)$/gm, '<li>$1</li>')
        // numbered list items
        .replace(/^\d+\. (.+)$/gm, '<li>$1</li>')
        // wrap consecutive <li> blocks in <ul>
        .replace(/(<li>.*<\/li>\n?)+/g, match => '<ul>' + match + '</ul>')
        // paragraphs — blank lines become <p> breaks
        .replace(/\n{2,}/g, '</p><p>')
        .replace(/^/, '<p>').replace(/$/, '</p>')
        // clean up <p> around block elements
        .replace(/<p>(<(?:h[123]|ul|hr)[^>]*>)/g, '$1')
        .replace(/(<\/(?:h[123]|ul|hr)>)<\/p>/g, '$1')
        // single newlines become <br> (inside paragraphs only)
        .replace(/([^>])\n([^<])/g, '$1<br>$2');
}

export default class GithubAgentPanel extends LightningElement {
    @api agentId;
    @api githubOwner;
    @api githubRepo;
    @api githubBranch;

    @track messages          = [];
    @track isWaiting         = false;
    @track isConnecting      = false;
    @track inputText         = '';
    @track activeTab         = 'chat';
    @track pendingItems      = '';
    @track isPendingLoading  = false;

    sessionId     = null;
    sequenceId    = 0;
    _disconnected = false;

    // ── Getters ───────────────────────────────────────────────────────────────

    get hasMessages() { return this.messages.length > 0; }

    get pendingItemsHtml() { return mdToHtml(this.pendingItems); }

    get isSendDisabled() {
        return this.isWaiting || this.isConnecting || !this.sessionId || !this.inputText.trim();
    }

    get isChatTab()    { return this.activeTab === 'chat'; }
    get isPendingTab() { return this.activeTab === 'pending'; }

    get chatTabClass()    { return 'tab-btn' + (this.isChatTab    ? ' tab-btn--active' : ''); }
    get pendingTabClass() { return 'tab-btn' + (this.isPendingTab ? ' tab-btn--active' : ''); }

    get isRefreshDisabled() {
        return this.isPendingLoading || this.isConnecting || !this.sessionId;
    }

    // ── Lifecycle ─────────────────────────────────────────────────────────────

    connectedCallback() {
        this._disconnected = false;
        this._startSession();
    }

    disconnectedCallback() {
        this._disconnected = true;
        if (this.sessionId) {
            endSession({ sessionId: this.sessionId }).catch(() => {});
            this.sessionId = null;
        }
    }

    async _startSession() {
        this.isConnecting = true;
        try {
            const sessionId = await createSession({
                agentId:     this.agentId,
                githubOwner: this.githubOwner || '',
                githubRepo:  this.githubRepo  || ''
            });
            if (this._disconnected) {
                endSession({ sessionId }).catch(() => {});
                return;
            }
            this.sessionId = sessionId;
            this._loadPendingItems();
        } catch (err) {
            if (!this._disconnected) {
                this._appendMessage('agent', 'Could not connect to agent: ' + this._errorText(err));
            }
        } finally {
            this.isConnecting = false;
        }
    }

    // ── Pending Items ─────────────────────────────────────────────────────────

    get _pendingPrompt() {
        const branch = this.githubBranch ? '\nbranch: ' + this.githubBranch : '';
        return 'list\n- commits not merged\n- PRs' + branch
            + '\n\nreview the list and propose the action plan, what needs to be worked in what order';
    }

    async _loadPendingItems() {
        if (!this.sessionId) return;
        this.isPendingLoading = true;
        this.pendingItems     = '';
        this.sequenceId      += 1;
        try {
            const response = await sendMessage({
                sessionId:   this.sessionId,
                userMessage: this._pendingPrompt,
                sequenceId:  this.sequenceId
            });
            this.pendingItems = response || '(no response)';
        } catch (err) {
            this.pendingItems = 'Error loading pending items: ' + this._errorText(err);
        } finally {
            this.isPendingLoading = false;
        }
    }

    handleRefreshPending() {
        this._loadPendingItems();
    }

    // ── Tabs ──────────────────────────────────────────────────────────────────

    handleTabChat()    { this.activeTab = 'chat'; }
    handleTabPending() { this.activeTab = 'pending'; }

    // ── Chat ──────────────────────────────────────────────────────────────────

    async handleSend() {
        if (this.isSendDisabled) return;

        const text = this.inputText.trim();
        this.inputText = '';
        this._appendMessage('user', text);
        this.isWaiting   = true;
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
        if (event.key === 'Enter') this.handleSend();
    }

    handleInput(event) {
        this.inputText = event.target.value;
    }

    // ── Header actions ────────────────────────────────────────────────────────

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }

    async handleReset() {
        if (this.sessionId) {
            const oldSession = this.sessionId;
            this.sessionId   = null;
            endSession({ sessionId: oldSession }).catch(() => {});
        }
        this.messages     = [];
        this.pendingItems = '';
        this.sequenceId   = 0;
        await this._startSession();
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    _appendMessage(role, text) {
        const html = role === 'agent' ? mdToHtml(text) : null;
        this.messages = [
            ...this.messages,
            { id: Date.now() + Math.random(), text, html, cssClass: 'msg ' + role }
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
