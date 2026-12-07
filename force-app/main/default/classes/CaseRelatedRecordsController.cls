public without sharing class CaseRelatedRecordsController {

    public class ComboboxOption {
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String value { get; set; }
        
        public ComboboxOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class RelatedRecordsWrapper {
        @AuraEnabled public List<ComboboxOption> offers { get; set; }
        @AuraEnabled public List<ComboboxOption> unitSales { get; set; }
        @AuraEnabled public List<ComboboxOption> invoices { get; set; }
        @AuraEnabled public List<ComboboxOption> leads { get; set; }
        
        public RelatedRecordsWrapper() {
            this.offers = new List<ComboboxOption>();
            this.unitSales = new List<ComboboxOption>();
            this.invoices = new List<ComboboxOption>();
            this.leads = new List<ComboboxOption>();
        }
    }

    @AuraEnabled(cacheable=true)
    public static RelatedRecordsWrapper getCustomerRecords() {
        RelatedRecordsWrapper wrapper = new RelatedRecordsWrapper();
        
        
            User u = [SELECT ContactId, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            Id accId = u.AccountId;
            Id conId = u.ContactId;
            
            if(accId == null && conId == null) {
                return wrapper;
            } 

            // 1. Fetch Offers
            if (conId != null) {
            try {
                for (Offer__c off : [
                    SELECT Id, Name, Project__r.Name
                    FROM Offer__c
                    WHERE Contact__c = :conId
                ]) {
                    String optLabel = off.Name;

                    if (off.Project__r != null &&
                        off.Project__r.Name != null) {

                        optLabel += ' - ' + off.Project__r.Name;
                    }

                    wrapper.offers.add(
                        new ComboboxOption(optLabel, off.Id)
                    );
                }
            } catch (Exception e) {
                System.debug(
                    'Error fetching Offers: ' +
                    e.getMessage()
                );
            }
        }

            // 2. Fetch Unit Sales
            if (accId != null) {
            try {
                for (Unit_Sale__c us : [
                    SELECT Id, Name, Unit__r.Name
                    FROM Unit_Sale__c
                    WHERE Corporate_customer__c = :accId
                ]) {
                    String optLabel = us.Name;

                    if (us.Unit__r != null &&
                        us.Unit__r.Name != null) {

                        optLabel += ' - Unit: ' + us.Unit__r.Name;
                    }

                    wrapper.unitSales.add(
                        new ComboboxOption(optLabel, us.Id)
                    );
                }
            } catch (Exception e) {
                System.debug(
                    'Error fetching Unit Sales: ' +
                    e.getMessage()
                );
            }
        }

            // 3. Fetch Invoices
            if (accId != null) {
            try {
                for (Invoice__c inv : [
                    SELECT Id, Name, Invoice_Amount__c
                    FROM Invoice__c
                    WHERE Contact__c = :conId
                ]) {
                    String optLabel = inv.Name;

                    if (inv.Invoice_Amount__c != null) {
                        optLabel += ' (' +
                            inv.Invoice_Amount__c +
                            ')';
                    }

                    wrapper.invoices.add(
                        new ComboboxOption(optLabel, inv.Id)
                    );
                }
            } catch (Exception e) {
                System.debug(
                    'Error fetching Invoices: ' +
                    e.getMessage()
                );
            }
        }

            // 4. Fetch Leads (Enquiries)
            if (conId != null) {
                try {
                    List<Lead> customerLeads = GetMyEnquiries.getMyEnquiries();

                    System.debug(
                        '### LEAD DEBUG - GetMyEnquiries returned: ' +
                        customerLeads.size()
                    );

                    for (Lead ld : customerLeads) {

                        String optLabel = ld.Enquiry_Number__c != null
                            ? ld.Enquiry_Number__c
                            : 'Enquiry';

                        if (ld.Interested_In_Project__r != null &&
                            ld.Interested_In_Project__r.Name != null) {

                            optLabel += ' - ' +
                                ld.Interested_In_Project__r.Name;
                        }

                        wrapper.leads.add(
                            new ComboboxOption(
                                optLabel,
                                String.valueOf(ld.Id)
                            )
                        );

                        System.debug(
                            '### LEAD DEBUG - Added option: ' +
                            optLabel +
                            ' | Id: ' +
                            ld.Id
                        );
                    }

                    System.debug(
                        '### LEAD DEBUG - Final wrapper leads size: ' +
                        wrapper.leads.size()
                    );

                } catch (Exception e) {
                    System.debug(
                        '### LEAD DEBUG - Error fetching Leads: ' +
                        e.getMessage() +
                        ' | Line: ' +
                        e.getLineNumber()
                    );
                }
            }

        return wrapper;
    }
    
}