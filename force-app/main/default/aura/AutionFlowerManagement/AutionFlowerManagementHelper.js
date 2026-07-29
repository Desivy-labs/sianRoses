({
	helperMethod : function() {
		
	},
    fecthAutionStock: function(component,event)
    {
        component.set("v.loadingSpinner",true);
        var action = component.get('c.fetchAvailableStockIn');
        action.setParams({"flowerName":component.get("v.flowerName")});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.loadingSpinner",false);
                component.set("v.stockins",rows);
                component.set("v.showMessage",false);
            }
            else if (state === "ERROR") 
            {
                 component.set("v.loadingSpinner",false)
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
            
        }))
        $A.enqueueAction(action);
        
    },
    selectedAuctionOrderHlper : function(component,event,selectedStocks)
    {
        
        var stocks=component.get("v.stockins");
        var stockArray = [];
        for(var x=0; x<stocks.length; x++)
        {
            if(selectedStocks.indexOf(stocks[x].stockId)>-1)
            {
                stockArray.push(stocks[x]);
            }
        }
        component.set("v.stockinSales",stockArray);
        component.set("v.auctionTabSelection","confirmVariety");
        console.log(JSON.stringify(component.get("v.stockinSales")));
       
        /*var action = component.get('c.createAuctionOrderRecords');
        action.setParams({"stocks":JSON.stringify(stockArray),'deliverydate':deliverydat,'accountid':accId,"accountName":accountNam});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.fecthAutionStock(component,event);
                component.set("v.loadingSpinner",false);
                this.alertActionStatus("Auction creation","Auction order has been created successfully","success");
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);*/
       
    },
    createAuctionOrderHlper : function(component, event)
    {
        component.set("v.loadingSpinner",true);
        var accId = component.get("v.accountId");
        var deliverydat = component.get("v.deliverydate");
        var accountNam = component.get("v.accountName");
        var stockins = component.get("v.stockinSales");
        var action = component.get('c.createAuctionOrderRecords');
        console.log(JSON.stringify(stockins));
        action.setParams({"stocks":JSON.stringify(stockins),'deliverydate':deliverydat,'accountid':accId,"accountName":accountNam});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.fecthAutionStock(component,event);
                component.set("v.loadingSpinner",false);
                component.set("v.stockinSales",null);
                this.alertActionStatus("Auction creation","Auction order has been created successfully","success");
                component.set("v.showMessage",false);
                
            }
            else if (state === "ERROR") 
            {
                component.set("v.loadingSpinner",false)
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
            
        }))
        $A.enqueueAction(action);
        
    },
    alertActionStatus : function(title, message,type)
    {
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : title, 
            'message' : message,
            'type': type
        }); 
        showToast.fire(); 
    }
})