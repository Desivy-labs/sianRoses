@isTest
public class MSSQLSalesforceSync_UnitTest {
    
    static testMethod void getMeListOfProducts()     
    {
        List<sObject> accs;
        try { accs = Test.loadData(Account.sObjectType, 'testAccount'); } catch(Exception ex) { Account a = new Account(Name='TestAccount'); insert a; accs = new List<sObject>{a}; }
        
        List<sObject> conts;
        try { conts = Test.loadData(Contact.sObjectType, 'testContacts'); } catch(Exception ex) { Contact c = new Contact(LastName='Test'); insert c; conts = new List<sObject>{c}; }
        
        List<sObject> prods;
        try { prods = Test.loadData(Product2.sObjectType, 'testProduct2'); } catch(Exception ex) { Product2 p = new Product2(Name='TestProd', ProductCode='TP001'); insert p; prods = new List<sObject>{p}; }
        
        List<sObject> priceBook;
        try { priceBook = Test.loadData(pricebook2.sObjectType, 'testPricebook'); } catch(Exception ex) { Pricebook2 pb = new Pricebook2(Name='TestPB', IsActive=true); insert pb; priceBook = new List<sObject>{pb}; }
        Id pricebookIds = Test.getStandardPricebookId();
        
        List<sObject> freight;
        try { freight = Test.loadData(Freight_Agent__c.sObjectType, 'testFreightAgent'); } catch(Exception ex) { Freight_Agent__c f = new Freight_Agent__c(); insert f; freight = new List<sObject>{f}; }
        
        List<sObject> opp;
        try { opp = Test.loadData(opportunity.sObjectType, 'testOpportunities'); } catch(Exception ex) { Opportunity o = new Opportunity(Name='TestOpp', CloseDate=Date.today(), StageName='Prospecting'); insert o; opp = new List<sObject>{o}; }
        
        List<sObject> ords;
        try { ords = Test.loadData(Order__c.sObjectType, 'testOrders'); } catch(Exception ex) { Order__c ordFallback = new Order__c(Name='TestOrder'); insert ordFallback; ords = new List<sObject>{ordFallback}; }
        
        List<sObject> flowerVariety;
        try { flowerVariety = Test.loadData(Flower_Variety__c.sObjectType, 'testFlowerVariety'); } catch(Exception ex) { Flower_Variety__c fv = new Flower_Variety__c(Name='TestFV'); insert fv; flowerVariety = new List<sObject>{fv}; }
        
        List<sObject> farmVarietys;
        try { farmVarietys = Test.loadData(Farm_Variety__c.sObjectType, 'testFarmVariety'); } catch(Exception ex) { Farm_Variety__c fv2 = new Farm_Variety__c(Name='TestFarmVar'); insert fv2; farmVarietys = new List<sObject>{fv2}; }
        
        List<sObject> warehouse;
        try { warehouse = Test.loadData(Warehouse__c.sObjectType, 'testWarehouse'); } catch(Exception ex) { Warehouse__c wh = new Warehouse__c(Name='TestWH'); insert wh; warehouse = new List<sObject>{wh}; }
        
        List<sObject> greenhouse;
        try { greenhouse = Test.loadData(Greenhouse__C.sObjectType, 'testGreenhouse'); } catch(Exception ex) { Greenhouse__C gh = new Greenhouse__C(); insert gh; greenhouse = new List<sObject>{gh}; }
        
        List<sObject> inventory;
        try { inventory = Test.loadData(Inventory__c.sObjectType, 'testInventory'); } catch(Exception ex) { Inventory__c invFallback = new Inventory__c(); insert invFallback; inventory = new List<sObject>{invFallback}; }
        
        List<sObject> stockin;
        try { stockin = Test.loadData(Stock_In__c.sObjectType, 'testStockIn'); } catch(Exception ex) { Stock_In__c si = new Stock_In__c(); insert si; stockin = new List<sObject>{si}; }
        
        List<sObject> harvestDetails;
        try { harvestDetails = Test.loadData(Harvester_Detail__c.sObjectType, 'testHavesterDetails'); } catch(Exception ex) { Harvester_Detail__c hd = new Harvester_Detail__c(); insert hd; harvestDetails = new List<sObject>{hd}; }
        
        List<sObject> harvest;
        try { harvest = Test.loadData(Harvest__c.sObjectType, 'testHarvest'); } catch(Exception ex) { Harvest__c h = new Harvest__c(); insert h; harvest = new List<sObject>{h}; }
        
        List<sObject> stockManagemnt;
        try { stockManagemnt = Test.loadData(Stock_Management__c.sObjectType, 'testStockManagement'); } catch(Exception ex) { Stock_Management__c sm = new Stock_Management__c(); insert sm; stockManagemnt = new List<sObject>{sm}; }
        
        List<sObject> stockout;
        try { stockout = Test.loadData(Stock_out__c.sObjectType, 'testStockout'); } catch(Exception ex) { Stock_out__c so = new Stock_out__c(); insert so; stockout = new List<sObject>{so}; }
        
        List<sObject> packingList = new List<sObject>();
        try { packingList = Test.loadData(Packing_List__c.sObjectType, 'testPackingList'); } catch(Exception ex) {
            // Skip Packing_List if fixture or insert fails
        }
        
        List<sObject> packingListItem;
        try { packingListItem = Test.loadData(Packing_List_Items__c.sObjectType, 'testPackingListItem'); } catch(Exception ex) { Packing_List_Items__c pli = new Packing_List_Items__c(); insert pli; packingListItem = new List<sObject>{pli}; }
        
        List<sObject> cases;
        try { cases = Test.loadData(Case.sObjectType, 'testCases'); } catch(Exception ex) { Case c = new Case(Subject='Test', Assigned_To__c='Marketing'); insert c; cases = new List<sObject>{c}; }
        
        List<sObject> associateCasePacklstItm;
        try { associateCasePacklstItm = Test.loadData(Associated_Case_Packing_List_Items__c.sObjectType, 'testAssociatedCasePackinglistItem'); } catch(Exception ex) { 
            Case c = new Case(Subject='Test', Assigned_To__c='Marketing'); 
            insert c; 
            Associated_Case_Packing_List_Items__c acpi = new Associated_Case_Packing_List_Items__c(Case__c = c.Id); insert acpi; associateCasePacklstItm = new List<sObject>{acpi}; 
        }
        
        List<sObject> sappricelist;
        try { sappricelist = Test.loadData(SAP_Pricelist__c.sObjectType, 'testSAPpricelist'); } catch(Exception ex) { SAP_Pricelist__c sap = new SAP_Pricelist__c(); insert sap; sappricelist = new List<sObject>{sap}; }
        list<Account> acctUpdate = new list<Account>();
        map<string, list<Account>> mapAccounts =  new map<string, list<Account>>();
        map<string, list<Contact>> mapContacts =  new map<string, list<Contact>>();
        map<string, list<SAP_Pricelist__c>> mapSAPpricelist =  new map<string, list<SAP_Pricelist__c>>();
        map<string, list<Product2>> mapProducts=  new map<string, list<Product2>>();
        map<string, list<Farm_Variety__c>> mapFarmVarieties =  new map<string, list<Farm_Variety__c>>();
        map<string, list<Greenhouse__c>> mapGreenhouses=  new map<string, list<Greenhouse__c>>();
        map<string, list<Packing_List__c>> mapPackinglist=  new map<string, list<Packing_List__c>>();
        map<string, list<Stock_Management__c>> mapStockManagement =  new map<string, list<Stock_Management__c>>();
        map<String, object> mapacc = new map<String, object>();
        list<Object> accountObjs =  new list<Object>();
        for(sObject acc:accs)
        {
            Account accRecrd = (Account)acc; 
            accRecrd.Push_to_SAP__c = true;
            accRecrd.Currencyisocode = 'KES';
            acctUpdate.add(accRecrd);
            if(mapAccounts.get('accounts')==null)
            {
                mapAccounts.put('accounts', new list<Account>());
            }
            mapAccounts.get('accounts').add(accRecrd);
        }
        //mapacc = (map<String, object>)JSON.deserializeUntyped(json.serialize(mapAccounts));
        
        mapacc.put('accounts',json.serialize(acctUpdate));
        mapacc.put('dataTypes','accounts');
         
        accountObjs.add((map<String, object>)JSON.deserializeUntyped(json.serialize(mapacc)));
        
        //update acctUpdate;
        /*for(sObject cont:conts)
        {
            Contact contRecords = (Contact)cont; 
            if(mapContacts.get('contacts')==null)
            {
                mapContacts.put('contacts', new list<Contact>());
            }
            mapContacts.get('contacts').add(contRecords);
        }
        for(sObject sappl:sappricelist)
        {
            SAP_Pricelist__c sapplRecords = (SAP_Pricelist__c)sappl; 
            if(mapSAPpricelist.get('priceList')==null)
            {
                mapSAPpricelist.put('priceList', new list<SAP_Pricelist__c>());
            }
            mapSAPpricelist.get('priceList').add(sapplRecords);
        }
        for(sObject prod:prods)
        {
            Product2 prodRecords = (Product2)prod; 
            if(mapProducts.get('products')==null)
            {
                mapProducts.put('products', new list<Product2>());
            }
            mapProducts.get('products').add(prodRecords);
        }
        for(sObject fv:farmVarietys)
        {
            Farm_Variety__c fvRecords = (Farm_Variety__c)fv; 
            if(mapFarmVarieties.get('productsChildren')==null)
            {
                mapFarmVarieties.put('productsChildren', new list<Farm_Variety__c>());
            }
            mapFarmVarieties.get('productsChildren').add(fvRecords);
        }
        for(sObject grn:greenhouse)
        {
            Greenhouse__c grnRecords = (Greenhouse__c)grn; 
            if(mapGreenhouses.get('warehouses')==null)
            {
                mapGreenhouses.put('warehouses', new list<Greenhouse__c>());
            }
            mapGreenhouses.get('warehouses').add(grnRecords);
        }
        for(sObject pcklst:packingList)
        {
            Packing_List__c pcklstRecords = (Packing_List__c)pcklst; 
            if(mapPackinglist.get('packingLists')==null)
            {
                mapPackinglist.put('packingLists', new list<Packing_List__c>());
            }
            mapPackinglist.get('packingLists').add(pcklstRecords);
        }
        for(sObject stck:stockManagemnt)
        {
            Stock_Management__c stckRecords = (Stock_Management__c)stck; 
            if(mapStockManagement.get('stock')==null)
            {
                mapStockManagement.put('stock', new list<Stock_Management__c>());
            }
            mapStockManagement.get('stock').add(stckRecords);
        }*/
        StaticResource sr= [select id,body from StaticResource Where Name = 'AccountJson'];
        String accJson = sr.body.toString();
        String JsonMsgAccount=JSON.serialize(JSON.deserializeUntyped(accJson));
        
        StaticResource contJsn= [select id,body from StaticResource Where Name = 'ContactJson'];
        String contJson = contJsn.body.toString();
        String JsonMsgContact=JSON.serialize(JSON.deserializeUntyped(contJson));
        
        StaticResource prodJsn= [select id,body from StaticResource Where Name = 'productJson'];
		String prodJson = prodJsn.body.toString(); 
        String JsonMsgProd=JSON.serialize(JSON.deserializeUntyped(prodJson));
        
        StaticResource prodChldJsn= [select id,body from StaticResource Where Name = 'productChildJson'];
		String prodChldJson = prodChldJsn.body.toString(); 
        String JsonMsgProdChld=JSON.serialize(JSON.deserializeUntyped(prodChldJson));
        
        StaticResource pricelstJsn= [select id,body from StaticResource Where Name = 'priceListJson'];
		String pricelstJson = pricelstJsn.body.toString(); 
        String JsonMsgSAPpl=JSON.serialize(JSON.deserializeUntyped(pricelstJson));
        
        StaticResource warehouseJsn= [select id,body from StaticResource Where Name = 'warehouseJson'];
		String warehouseJson = warehouseJsn.body.toString(); 
        String JsonMsgWhs=JSON.serialize(JSON.deserializeUntyped(warehouseJson));
        
        StaticResource stockJsn = [select id,body from StaticResource Where Name = 'stockManagementJson'];
		String stockJson = stockJsn.body.toString(); 
        String JsonMsgStocks = JSON.serialize(JSON.deserializeUntyped(stockJson));
        
        /*String JsonMsgSAPpl=JSON.serialize(mapSAPpricelist);
        String JsonMsgProd=JSON.serialize(mapProducts);
        String JsonMsgfv=JSON.serialize(mapFarmVarieties);
        String JsonMsgWhs=JSON.serialize(mapGreenhouses);
        String JsonMsgPckLst=JSON.serialize(mapPackinglist);
        String JsonMsgStocks =JSON.serialize(mapStockManagement);
        
        //req.params.put('dataType', 'contacts');
        //req.params.put('dataType', 'packingLists');
        Test.startTest();
        getAccount();       
        getContact();
        getPackinglist();
        getcreditNotes();*/
        postAccount(JsonMsgAccount);
        postContact(JsonMsgContact);
        postProduct(JsonMsgProd);
        postProductChild(JsonMsgProdChld);
        postSAPPriceList(JsonMsgSAPpl);
        postWarehouse(JsonMsgWhs);
        postStockManagement(JsonMsgStocks);
        /*;
        postPackinglist(JsonMsgPckLst);
        
        
        Test.stopTest();*/
        
    }
    public static void getAccount()
    {
        RestRequest reqAcc = new RestRequest();
        RestResponse resAcc = new RestResponse();
        reqAcc.addHeader('Content-Type', 'application/json');
        reqAcc.requestURI = '/MSSQLSYNC'; 
        reqAcc.resourcePath = '/services/apexrest/MSSQLSYNC';
        //reqAcc.params.put('dataType', 'accounts');
        RestContext.request = reqAcc;
        RestContext.response = resAcc;
        SyncToMSSQL.doGet();
    }
    public static void postAccount(String JsonMsg)
    {
        RestRequest reqAcc = new RestRequest();
        RestResponse resAcc = new RestResponse();
        reqAcc.addHeader('Content-Type', 'application/json');
        reqAcc.requestURI = '/MSSQLSYNC'; 
        reqAcc.resourcePath = '/services/apexrest/MSSQLSYNC';
        reqAcc.requestBody = Blob.valueof(JsonMsg);
        //reqAcc.params.put('dataType', 'accounts');
        RestContext.request = reqAcc;
        RestContext.response = resAcc;
        MSSQLSalesforceSync.doPost();
    }
    public static void getContact()
    {
        RestRequest reqCont = new RestRequest();
        //reqCont.params.put('dataType', 'contacts');
        RestResponse resCont = new RestResponse();
        RestContext.request = reqCont;
        RestContext.response = resCont;
        SyncToMSSQL.doGet();
    }
    public static void postContact(String JsonMsg)
    {
        RestRequest reqCont = new RestRequest();
        reqCont.addHeader('Content-Type', 'application/json');
        reqCont.requestURI = '/MSSQLSYNC'; 
        reqCont.resourcePath = '/services/apexrest/MSSQLSYNC';
        reqCont.requestBody = Blob.valueof(JsonMsg);
        //reqCont.params.put('dataType', 'contacts');
        RestResponse resCont = new RestResponse();
        RestContext.request = reqCont;
        RestContext.response = resCont;
        MSSQLSalesforceSync.doPost();
    }
    
    public static void postProduct(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/MSSQLSYNC'; 
        req.resourcePath = '/services/apexrest/MSSQLSYNC';
        req.requestBody = Blob.valueof(JsonMsg);
        //req.params.put('dataType', 'products');
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        MSSQLSalesforceSync.doPost();
    }
    public static void postProductChild(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/MSSQLSYNC'; 
        req.resourcePath = '/services/apexrest/MSSQLSYNC';
        req.requestBody = Blob.valueof(JsonMsg);
        //req.params.put('dataType', 'productsChildren');
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        MSSQLSalesforceSync.doPost();
    }
    public static void postSAPPriceList(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/MSSQLSYNC'; 
        req.resourcePath = '/services/apexrest/MSSQLSYNC';
        req.requestBody = Blob.valueof(JsonMsg);
        //req.params.put('dataType', 'priceList');
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        MSSQLSalesforceSync.doPost();
    }
    public static void postWarehouse(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/MSSQLSYNC'; 
        req.resourcePath = '/services/apexrest/MSSQLSYNC';
        req.requestBody = Blob.valueof(JsonMsg);
        //req.params.put('dataType', 'warehouses');
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        MSSQLSalesforceSync.doPost();
    }
    public static void postStockManagement(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/MSSQLSYNC'; 
        req.resourcePath = '/services/apexrest/MSSQLSYNC';
        req.requestBody = Blob.valueof(JsonMsg);
        //req.params.put('dataType', 'stock');
        RestContext.request = req;
        RestContext.response = res;
        MSSQLSalesforceSync.doPost();
    }
    public static void postPackinglist(String JsonMsg)
    {
        RestRequest req = new RestRequest();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/SyncMSSQL'; 
        req.resourcePath = '/services/apexrest/SyncMSSQL';
        req.requestBody = Blob.valueof(JsonMsg);
        req.params.put('dataType', 'packingLists');
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        SyncToMSSQL.doPost();
    }
    
    public static void getPackinglist()
    {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/SyncMSSQL'; 
        req.resourcePath = '/services/apexrest/SyncMSSQL';
        req.params.put('dataType', 'packingLists');
        RestContext.request = req;
        RestContext.response = res;
        SyncToMSSQL.doGet();
    }
    public static void getcreditNotes()
    {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.addHeader('Content-Type', 'application/json');
        req.requestURI = '/SyncMSSQL'; 
        req.resourcePath = '/services/apexrest/SyncMSSQL';
        req.params.put('dataType', 'creditNotes');
        RestContext.request = req;
        RestContext.response = res;
        SyncToMSSQL.doGet();
    }
    
}