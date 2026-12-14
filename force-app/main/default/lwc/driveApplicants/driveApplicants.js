import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import getDriveApplicants from '@salesforce/apex/PlacementAnalyticsController.getDriveApplicants';
import updateApplicationStatus from '@salesforce/apex/PlacementAnalyticsController.updateApplicationStatus';

const ROW_ACTIONS = [
    { label: 'Shortlist', name: 'Shortlisted' },
    { label: 'Move to Interview', name: 'Interview' },
    { label: 'Select (Issue Offer)', name: 'Selected' },
    { label: 'Reject', name: 'Rejected' }
];

const COLUMNS = [
    { label: 'App #', fieldName: 'applicationName', type: 'text' },
    { label: 'Student', fieldName: 'studentName', type: 'text' },
    { label: 'Branch', fieldName: 'branch', type: 'text' },
    {
        label: 'CGPA',
        fieldName: 'cgpa',
        type: 'number',
        typeAttributes: { minimumFractionDigits: 2, maximumFractionDigits: 2 }
    },
    { label: 'Status', fieldName: 'status', type: 'text' },
    {
        label: 'Applied On',
        fieldName: 'appliedOn',
        type: 'date-local',
        typeAttributes: { year: 'numeric', month: 'short', day: '2-digit' }
    },
    {
        type: 'action',
        typeAttributes: { rowActions: ROW_ACTIONS }
    }
];

export default class DriveApplicants extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    applicants = [];
    errorMessage;
    isLoading = true;
    wiredApplicantsResult;

    @wire(getDriveApplicants, { driveId: '$recordId' })
    wiredApplicants(result) {
        this.wiredApplicantsResult = result;
        this.isLoading = false;
        if (result.data) {
            this.applicants = result.data;
            this.errorMessage = undefined;
        } else if (result.error) {
            this.applicants = [];
            this.errorMessage = result.error?.body?.message || 'Unable to load drive applicants.';
        }
    }

    get hasApplicants() {
        return !this.isLoading && !this.errorMessage && this.applicants && this.applicants.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && !this.errorMessage && (!this.applicants || this.applicants.length === 0);
    }

    async handleRowAction(event) {
        const newStatus = event.detail.action.name;
        const row = event.detail.row;
        if (!newStatus || !row?.applicationId) {
            return;
        }

        this.isLoading = true;
        try {
            await updateApplicationStatus({ applicationId: row.applicationId, newStatus });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Status Updated',
                message: `${row.studentName} marked as ${newStatus}.`,
                variant: 'success'
            }));
            await refreshApex(this.wiredApplicantsResult);
            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Update Failed',
                message: error?.body?.message || error?.message || 'Unable to update status.',
                variant: 'error'
            }));
        } finally {
            this.isLoading = false;
        }
    }
}
