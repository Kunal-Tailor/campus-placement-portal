/**
 * @description Test data factory for Campus Placement Portal unit tests.
 */
@isTest
public class TestDataFactory {

    public static List<Student__c> createStudents(Integer count, String branch, Decimal cgpa, Integer backlogs) {
        List<Student__c> students = new List<Student__c>();
        for (Integer i = 0; i < count; i++) {
            students.add(new Student__c(
                Name = 'Test Student ' + i,
                Email__c = 'student' + i + '_' + Math.abs(Crypto.getRandomInteger()) + '@college.edu',
                Branch__c = branch,
                CGPA__c = cgpa,
                Backlogs__c = backlogs,
                Placement_Status__c = 'Not Placed'
            ));
        }
        insert students;
        return students;
    }

    public static Company__c createCompany(String name, String industry, Decimal packageLpa, Decimal minCgpa, String allowedBranches) {
        Company__c comp = new Company__c(
            Name = name,
            Industry__c = industry,
            Package_LPA__c = packageLpa,
            Min_CGPA__c = minCgpa,
            Allowed_Branches__c = allowedBranches,
            Website__c = 'https://example.com'
        );
        insert comp;
        return comp;
    }

    public static Placement_Drive__c createDrive(Id companyId, String status, Decimal minCgpa, Date driveDate) {
        Placement_Drive__c drive = new Placement_Drive__c(
            Company__c = companyId,
            Status__c = status,
            Min_CGPA__c = minCgpa,
            Drive_Date__c = driveDate
        );
        insert drive;
        return drive;
    }
}
