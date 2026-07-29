({
	myAction : function(component, event, helper) {
		
	},
    fetchStocks : function(component, event, helper) {
		
        helper.fecthAutionStock(component, event);
	},
    accountLookupEvent : function(component, event, helper)
    {
       var evnt = event.getParam("searchString"); 
       component.set("v.accountId",evnt.Id);
       component.set("v.accountName",evnt.Name);
    },
    flowerVarietyLookUp : function(component, event, helper)
    {
        var evnt = event.getParam("searchString"); 
        component.set("v.flowerId",evnt.Id);
       component.set("v.flowerName",evnt.Name);
    },
    checkboxSelect: function(component, event, helper) {
        
        var totalStocks = component.get("v.totalStocks");
        
        // get the selected checkbox value  
        var selectedRec = event.getSource().get("v.value");
        // get the selectedCount attrbute value(default is 0) for add/less numbers. 
        var getSelectedNumber = component.get("v.selectedCount");
        // check, if selected checkbox value is true then increment getSelectedNumber with 1 
        // else Decrement the getSelectedNumber with 1     
        if (selectedRec == true) {
            totalStocks += parseInt(event.getSource().get("v.name").QuantityAllocation);
            getSelectedNumber++;
            
        } else {
            getSelectedNumber--;
            
            totalStocks -= parseInt(event.getSource().get("v.name").QuantityAllocation);

        }
        
        // set the actual value on selectedCount attribute to show on header part. 
        component.set("v.selectedCount", getSelectedNumber);
        
        // If the local ID is unique[in single record case], find() returns the component. not array
       
        if(totalStocks>0)
        {
            component.set("v.totalStocks",totalStocks);
        }
        else
        {
            component.set("v.totalStocks",0);
        }
        
    },
    // For select all Checkboxes 
    selectAll: function(component, event, helper) {
       
            component.set("v.totalStocks",0);
     
        //get the header checkbox value  
        var selectedHeaderCheck = event.getSource().get("v.value");
         var totalStocks = component.get("v.totalStocks");
        // get all checkbox on table with "boxPack" aura id (all iterate value have same Id)
        // return the List of all checkboxs element 
        var getAllId = component.find("boxPack");
        // If the local ID is unique[in single record case], find() returns the component. not array   
        if(! Array.isArray(getAllId)){
            if(selectedHeaderCheck == true){ 
                component.find("boxPack").set("v.value", true);
                component.set("v.selectedCount", 1);
                totalStocks =parseInt(getAllId.get("v.name").QuantityAllocation);
               
            }else{
                component.find("boxPack").set("v.value", false);
                component.set("v.selectedCount", 0);
                totalStocks = 0;
            }
        }else{
            // check if select all (header checkbox) is true then true all checkboxes on table in a for loop  
            // and set the all selected checkbox length in selectedCount attribute.
            // if value is false then make all checkboxes false in else part with play for loop 
            // and select count as 0 
            if (selectedHeaderCheck == true) {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", true);
                    component.set("v.selectedCount", getAllId.length);
                    totalStocks +=getAllId[i].get("v.name").QuantityAllocation;
                }
            } else {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", false);
                    component.set("v.selectedCount", 0);
                    totalStocks -=getAllId[i].get("v.name").QuantityAllocation;
                }
            } 
        } 
         console.log(component.get("v.selectedCount"))
        if(parseInt(component.get("v.selectedCount"))>0)
        {
            component.set("v.totalStocks",totalStocks);
        }
        else
        {
            component.set("v.totalStocks",0);
        }
        
        
    },
    selectedAuctionOrder : function(component, event, helper)
    {
        // create var for store record id's for selected checkboxes  
        var orderstock = [];
        
        // get all checkboxes 
        var getAllId = component.find("boxPack");
        
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                console.log(getAllId.get("v.name"))
                orderstock.push(getAllId.get("v.text"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {
                    orderstock.push(getAllId[i].get("v.text"));
                }
            }
        }
        console.log(orderstock)
        if(orderstock.length>0)
        {
            var deliverydate = component.get("v.deliverydate");
            var accountId = component.get("v.accountId");
            if(accountId == null || deliverydate==null )
            {
                helper.alertActionStatus("Account and delivery date validation","Make sure both account and date are not blank","error");
            }
            else
            {
                console.log(orderstock)
                component.set("v.stockinSales",null);
                 helper.selectedAuctionOrderHlper(component,event,orderstock);
            }
        }
        else
        {
             helper.alertActionStatus("Variety to allocate","Make sure make sure you have selected variety to allocate","error")
        }
    },
    createAuctionOrder : function(component, event, helper)
    {
        helper.createAuctionOrderHlper(component,event);
    },
    searchStock :  function(component, event, helper)
    {
        helper.fecthAutionStock(component,event)
    }
    
})