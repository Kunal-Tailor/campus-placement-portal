import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getPlacementKPIs from '@salesforce/apex/PlacementAnalyticsController.getPlacementKPIs';

export default class PlacementKpiSummary extends LightningElement {
    kpi;
    errorMessage;
    isLoading = true;
    wiredKpiResult;

    @wire(getPlacementKPIs)
    wiredKpis(result) {
        this.wiredKpiResult = result;
        this.isLoading = false;
        if (result.data) {
            this.kpi = result.data;
            this.errorMessage = undefined;
        } else if (result.error) {
            this.kpi = undefined;
            this.errorMessage = result.error?.body?.message || 'Unable to load placement KPIs.';
        }
    }

    async handleRefresh() {
        this.isLoading = true;
        try {
            await refreshApex(this.wiredKpiResult);
        } finally {
            this.isLoading = false;
        }
    }
}
