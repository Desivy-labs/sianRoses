({
    helperMethod : function() {
        
    },
    searchHelper : function(component,event,getInputkeyWord) {
        var controllerName = component.get("v.controllerName")
        var additionalDetails = component.get("v.additionalDetails");
        var additionalFilter = component.get("v.additionalFilter");
        var additionalFilter2 = component.get("v.additionalFilter2");
        var DeliveryDate = component.get("v.DeliveryDate");
        // call the apex class method 
        var action = component.get("c."+controllerName);
        var paramaters = {};
        if(getInputkeyWord)
        {
            paramaters['Variety'] = getInputkeyWord;
        }
        if(additionalFilter)
        {
            paramaters['farmName'] = additionalFilter ;
        }
        if(additionalFilter2)
        {
            paramaters['family'] = additionalFilter2;
        }
        if(DeliveryDate)
        {
            paramaters['DeliveryDate'] = DeliveryDate;
        }
        // set param to method  
        action.setParams(paramaters);
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                // if storeResponse size is equal 0 ,display No Result Found... message on screen.
                if (storeResponse.length == 0) {
                    component.set("v.Message", 'No Result Found...');
                } else {
                    component.set("v.Message", 'Search Result...');
                }
                console.log(storeResponse)
                // set searchResult list with return value from server.
                component.set("v.listOfSearchRecords", storeResponse);
                component.set('v.issearching', false);
            }
            
        });
        // enqueue the Action  
        $A.enqueueAction(action);
        
    },
    fetchExistRecord : function(component,event)
    {
        var controllerName = component.get("v.controllerName")
        var existingRecord=component.get("v.existingRecord");
        var additionalFilter = component.get("v.additionalFilter");
        var additionalFilter2 = component.get("v.additionalFilter2");
        var DeliveryDate = component.get("v.DeliveryDate");
        if(existingRecord)
        {
            var paramaters = {};
            if(existingRecord)
            {
                paramaters['Variety'] = existingRecord;
            }
            if(additionalFilter)
            {
                paramaters['farmName'] = additionalFilter ;
            }
            if(additionalFilter2)
            {
                paramaters['family'] = additionalFilter2;
            }
            if(DeliveryDate)
            {
                paramaters['DeliveryDate'] = DeliveryDate;
            }
            console.log(paramaters)
            var action = component.get("c."+controllerName);
            action.setParams(paramaters);
            // set a callBack    
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    
                    var rows = response.getReturnValue();
                    if(rows.length>0)
                    {
                        component.set("v.selectedRecord", rows[0]); 
                        var compEvent = component.getEvent("customLookup");
                        compEvent.setParams({"searchString" : rows[0],"recordIndex" : component.get("v.recordIndex")}); 
                        // fire the event  
                        compEvent.fire();
                        var forclose = component.find("lookup-pill");
                        $A.util.addClass(forclose, 'slds-show');
                        $A.util.removeClass(forclose, 'slds-hide');
                        
                        
                        var forclose = component.find("searchRes");
                        $A.util.addClass(forclose, 'slds-is-close');
                        $A.util.removeClass(forclose, 'slds-is-open');
                        
                        var lookUpTarget = component.find("lookupField");
                        $A.util.addClass(lookUpTarget, 'slds-hide');
                        $A.util.removeClass(lookUpTarget, 'slds-show'); 
                        component.set("v.openProductModal", false);
                    }
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    console.error(errors);
                }
                
            });
            // enqueue the Action  
            $A.enqueueAction(action);
        }
        
    }
})