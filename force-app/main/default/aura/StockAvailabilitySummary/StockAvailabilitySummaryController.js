({
	myAction : function(component, event, helper) {
		
	},
    doInit : function(component, event, helper) {
        var currentDate=new Date().toJSON().slice(0,10);
        component.set("v.searchDate",currentDate);
        component.set("v.isstockSpinner",true);
        var UserId =  $A.get("$SObjectType.CurrentUser.Id");
        component.set("v.currentUserId", UserId);
        setTimeout(() => {
            console.log(JSON.stringify(component.get("v.currentUser")));
            component.set("v.selectedFarm",component.get("v.currentUser.Farm__c"))
            helper.fetchstockSummaryRecords(component);
        }, "1000");
        
        
    },
    search: function(component, event, helper) {
        component.set("v.isstockSpinner",true);
        //helper.fetchstockSummaryRecords(component);
        //helper.fetchstockStockAgeing(component);
        var selectedTab =  component.get("v.selectedTab");
        if(selectedTab){
            console.log(selectedTab)
            switch(selectedTab) {
                case 'stockSummary':
                    helper.fetchstockSummaryRecords(component);
                    break;
                case 'stockAgeing':
                    helper.fetchstockStockAgeing(component);
                    break;
                case 'stockShotFall':
                    helper.fetchBalanceSummaryRecords(component);
                    break;
                case 'stockPerFarm':
                    helper.fetchStocksPerFarm(component);
                    break;
                default:
                    helper.fetchstockSummaryRecords(component);
            }
        } 
    },
    changeTabType : function(component, event, helper) {
        
        var type = event.getSource().get("v.title");
        window.selectTabTitle=type;
        
    },
    
    genereatePDF : function(component, event, helper) {
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var farmOption = component.get("v.selectedTab");
        var includeHours = component.find('includeHours').get('v.checked');
        /*var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/StockAvailablitySummaryPDF?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
              "isredirect": "true"
            });
            genPDF.fire();*/
        
        window.open("/apex/StockAvailablitySummaryPDF?searchDate="+selectedDate+'&selectedFarm='+selectedFarm+'&stockPerFarm='+farmOption+'&includeHours='+includeHours, "_blank");
    },
    genereateCSV : function(component, event, helper)
    {
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var farmOption = component.get("v.selectedTab");
        var genCSV = $A.get("e.force:navigateToURL");
        var includeHours = component.find('includeHours').get('v.checked');
        /*genCSV.setParams({
            "url": "/apex/StockAvailablitySummaryCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
            "isredirect": "true"
        });
        genCSV.fire();*/
        window.open("/apex/StockAvailablitySummaryCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm+'&stockPerFarm='+farmOption+'&includeHours='+includeHours, "_blank");
    },
    generateRemainingPDF : function(component, event, helper) {
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var farmOption = component.get("v.selectedTab");
        var includeHours = component.find('includeHours').get('v.checked');
        /*var genPDF = $A.get("e.force:navigateToURL");
            genPDF.setParams({
              "url": "/apex/StockAvailablitySummaryPDF?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
              "isredirect": "true"
            });
            genPDF.fire();*/
        window.open("/apex/RemainingStockSummaryPDF?searchDate="+selectedDate+'&selectedFarm='+selectedFarm+'&stockPerFarm='+farmOption+'&includeHours='+includeHours, "_blank");
    },
    generateRemainingCSV : function(component, event, helper)
    {
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var farmOption = component.get("v.selectedTab");
        var genCSV = $A.get("e.force:navigateToURL");
        var includeHours = component.find('includeHours').get('v.checked');
        /*genCSV.setParams({
            "url": "/apex/StockAvailablitySummaryCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm,
            "isredirect": "true"
        });
        genCSV.fire();*/
        window.open("/apex/RemainingStockSummaryCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm+'&stockPerFarm='+farmOption+'&includeHours='+includeHours,"_blank");
    },
    genereateStockPerFarmCSV : function(component, event, helper){
        var selectedDate = component.get("v.searchDate");
        var selectedFarm = component.get("v.selectedFarm");
        var farmOption = component.get("v.selectedTab");
        var genCSV = $A.get("e.force:navigateToURL");
        var includeHours = component.find('includeHours').get('v.checked');
        window.open("/apex/StockAvailsPerFarmCSV?searchDate="+selectedDate+'&selectedFarm='+selectedFarm+'&stockPerFarm='+farmOption+'&includeHours='+includeHours,"_blank");
        //let separator = ',';
        //helper.downloadCSV('farmStocks',separator)
    },
    selectTab : function(component, event, helper)
    {
        var selectedTab = event.getSource().get("v.id");
        component.set("v.selectedTab",selectedTab);
        if(selectedTab){
            console.log(selectedTab)
            switch(selectedTab) {
                case 'stockSummary':
                    helper.fetchstockSummaryRecords(component);
                    break;
                case 'stockAgeing':
                    helper.fetchstockStockAgeing(component);
                    break;
                case 'stockShotFall':
                    helper.fetchBalanceSummaryRecords(component);
                    break;
                case 'stockPerFarm':
                    helper.fetchStocksPerFarm(component);
                    break;
                default:
                    helper.fetchstockSummaryRecords(component);
            }
        } 
        var type = event.getSource().get("v.title");
        window.selectTabTitle=type;
        
        if(type == 'stockAgeing'){
            console.log('Hi the am '+type);
        }
        
    },
    changeTabType : function(component, event, helper) {
        
        var type = event.getSource().get("v.id");
        window.selectTabTitle=type;
        if(type == "stockShotFall")
        {
            console.log('I am ===='+type);
            component.set("v.stockSummaryRecords",null);
            component.set("v.isstockSpinner",true);
            component.set("v.selectedTab",type);
            //helper.searchByDate(component);
        }
        
        
    },
    
    
})