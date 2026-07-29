@isTest
public class MapSAPAccountController_Unit_Test {
    
    static testmethod void testLoadData() {
        // Load the test accounts from the static resource
        List<sObject> accs = Test.loadData(Account.sObjectType, 'testAccount');
        List<sObject> conts = Test.loadData(Contact.sObjectType, 'testContacts');
        map<String,Id> mapAccoutERP = new map<String,Id>();
        list<Contact> updateContacts = new  list<Contact>();
        list<Contact> updateContacts2 = new  list<Contact>();
        list<Account> updateAccount = new  list<Account>();
         system.debug('Account=======================>'+accs);
       for(sObject acc:accs)
        {
            Account ac=(Account)acc;
            mapAccoutERP.put(ac.ERP_ID__c,ac.Id);
            if(ac.ERP_ID__c =='C200223')
            {
                ac.ERP_ID__c = 'C200231';
            }
            ac.Parent_Id__c = 'C200240';
            updateAccount.add(ac);
        }
        update updateAccount;
        for(sObject con:conts)
        {
            Contact cn=(Contact)con;
            
            if(cn.Account_Number__c == 'C200224')
            {
                cn.AccountId = null;
                cn.Account_Number__c = 'C200240';
            }
            else
            {
                cn.AccountId = mapAccoutERP.get(cn.Account_Number__c);
            }
            updateContacts.add(cn);
        }
        update updateContacts;
       
       
        // Verify that all 3 test accounts were created
        System.assert(accs.size() == 8);
        System.assert(conts.size() == 10);

        // Get first test account
        Account a1 = (Account)accs[0];
        String acctName = a1.Name;
        System.debug(acctName);

        // Perform some testing using the test records
    }

}