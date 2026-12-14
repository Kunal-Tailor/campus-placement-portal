import { createElement } from '@lwc/engine-dom';
import EligibleDrives from 'c/eligibleDrives';
import getEligibleDrives from '@salesforce/apex/PlacementEligibilityService.getEligibleDrives';
import applyToDrive from '@salesforce/apex/PlacementEligibilityService.applyToDrive';

jest.mock(
    '@salesforce/apex/PlacementEligibilityService.getEligibleDrives',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

jest.mock(
    '@salesforce/apex/PlacementEligibilityService.applyToDrive',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

describe('c-eligible-drives', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders datatable when eligible drives are returned', async () => {
        const element = createElement('c-eligible-drives', { is: EligibleDrives });
        element.recordId = 'a04000000000001AAA';
        document.body.appendChild(element);

        getEligibleDrives.emit([
            {
                driveId: 'a03000000000001AAA',
                driveName: 'DRV-0001',
                companyName: 'Google',
                packageLPA: 28.0,
                driveDate: '2026-12-28',
                minCgpa: 8.5
            }
        ]);

        await Promise.resolve();
        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table).not.toBeNull();
        expect(table.data.length).toBe(1);
    });

    it('renders empty state when no drives are eligible', async () => {
        const element = createElement('c-eligible-drives', { is: EligibleDrives });
        element.recordId = 'a04000000000002AAA';
        document.body.appendChild(element);

        getEligibleDrives.emit([]);
        await Promise.resolve();

        const emptyDiv = element.shadowRoot.querySelector('.empty-state');
        expect(emptyDiv).not.toBeNull();
        expect(emptyDiv.textContent).toContain('No eligible drives right now');
    });

    it('calls applyToDrive on row action', async () => {
        applyToDrive.mockResolvedValue();
        const element = createElement('c-eligible-drives', { is: EligibleDrives });
        element.recordId = 'a04000000000001AAA';
        document.body.appendChild(element);

        const driveRow = {
            driveId: 'a03000000000001AAA',
            driveName: 'DRV-0001',
            companyName: 'Google',
            packageLPA: 28.0,
            driveDate: '2026-12-28',
            minCgpa: 8.5
        };
        getEligibleDrives.emit([driveRow]);
        await Promise.resolve();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        table.dispatchEvent(new CustomEvent('rowaction', {
            detail: { action: { name: 'apply' }, row: driveRow }
        }));

        await Promise.resolve();
        expect(applyToDrive).toHaveBeenCalledWith({
            studentId: 'a04000000000001AAA',
            driveId: 'a03000000000001AAA'
        });
    });
});
