import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import getEligibleDrives from '@salesforce/apex/PlacementEligibilityService.getEligibleDrives';
import applyToDrive from '@salesforce/apex/PlacementEligibilityService.applyToDrive';

const COLUMNS = [
    { label: 'Company', fieldName: 'companyName', type: 'text' },
    {
        label: 'Package (LPA)',
        fieldName: 'packageLPA',
        type: 'number',
        typeAttributes: { minimumFractionDigits: 2, maximumFractionDigits: 2 }
    },
    {
        label: 'Drive Date',
        fieldName: 'driveDate',
        type: 'date-local',
        typeAttributes: { year: 'numeric', month: 'short', day: '2-digit' }
    },
    {
        label: 'Min CGPA',
        fieldName: 'minCgpa',
        type: 'number',
        typeAttributes: { minimumFractionDigits: 2, maximumFractionDigits: 2 }
    },
    {
        type: 'button',
        typeAttributes: {
            label: 'Apply',
            name: 'apply',
            title: 'Apply to this drive',
            variant: 'brand'
        }
    }
];

export default class EligibleDrives extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    drives = [];
    errorMessage;
    isLoading = true;
    wiredDrivesResult;

    @wire(getEligibleDrives, { studentId: '$recordId' })
    wiredDrives(result) {
        this.wiredDrivesResult = result;
        this.isLoading = false;

        if (result.data) {
            this.drives = result.data;
            this.errorMessage = undefined;
        } else if (result.error) {
            this.drives = [];
            this.errorMessage = this.reduceErrors(result.error);
        }
    }

    get hasDrives() {
        return !this.isLoading && !this.errorMessage && this.drives && this.drives.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && !this.errorMessage && (!this.drives || this.drives.length === 0);
    }

    async handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'apply') {
            await this.handleApply(row);
        }
    }

    async handleApply(row) {
        this.isLoading = true;
        try {
            await applyToDrive({ studentId: this.recordId, driveId: row.driveId });
            this.showToast('Application Submitted', `Successfully applied to ${row.companyName}.`, 'success');
            await refreshApex(this.wiredDrivesResult);
            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        } catch (error) {
            this.showToast('Unable to Apply', this.reduceErrors(error), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    reduceErrors(error) {
        if (!error) {
            return 'Unknown error';
        }
        if (typeof error === 'string') {
            return error;
        }
        if (error.body && error.body.message) {
            return error.body.message;
        }
        if (error.message) {
            return error.message;
        }
        return 'An unexpected error occurred.';
    }
}
