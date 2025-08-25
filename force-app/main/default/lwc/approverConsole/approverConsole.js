import { LightningElement, track } from 'lwc';
import listLargeOpps from '@salesforce/apex/ApprovalConsoleController.listLargeOpps';
import markApproved from '@salesforce/apex/ApprovalConsoleController.markApproved';
import markRejected from '@salesforce/apex/ApprovalConsoleController.markRejected';

export default class ApproverConsole extends LightningElement {
    @track rows = [];
    @track error;

    columns = [
        { label: 'Name', fieldName: 'name', type: 'text' },
        { label: 'Amount', fieldName: 'amount', type: 'currency' },
        { label: 'Stage', fieldName: 'stage', type: 'text' },
        { label: 'Description', fieldName: 'description', type: 'text' },
    ];

    connectedCallback() { this.refresh(); }

    refresh = () => {
        this.error = undefined;
        listLargeOpps()
            .then(data => { this.rows = data; })
            .catch(e => { this.error = e?.body?.message || e.message; });
    }

    get datatable() { return this.template.querySelector('lightning-datatable'); }

    approve = async () => {
        const dt = this.datatable;
        if (!dt) { this.error = 'Table not ready.'; return; }
        const sel = dt.getSelectedRows();
        if (!sel || !sel.length) { this.error = 'Select at least one row.'; return; }
        await Promise.all(sel.map(r => markApproved({ oppId: r.id })));
        this.refresh();
    }

    reject = async () => {
        const dt = this.datatable;
        if (!dt) { this.error = 'Table not ready.'; return; }
        const sel = dt.getSelectedRows();
        if (!sel || !sel.length) { this.error = 'Select at least one row.'; return; }
        await Promise.all(sel.map(r => markRejected({ oppId: r.id })));
        this.refresh();
    }
}
