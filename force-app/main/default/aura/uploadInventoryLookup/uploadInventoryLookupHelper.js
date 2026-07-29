({
	helperMethod : function() {
		
	},
    searchHelper : function(component,event,getInputkeyWord) {
        // call the apex class method 
        var action = component.get("c.fetchInventory");
        // set param to method  
        action.setParams({
            'searchKeyWord': getInputkeyWord
        });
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
                
                // set searchResult list with return value from server.
                component.set("v.listOfSearchRecords", storeResponse);
            }
            
        });
        // enqueue the Action  
        $A.enqueueAction(action);
        
    },
    existingInventoryRecords : function(component,event)
    {
        var invent = component.get("v.varietyValue");
        console.log(invent)
        var action = component.get("c.fetchInventory");
        action.setParams({
            'searchKeyWord': invent
        });   
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                console.log(storeResponse)
                var inventoryObject = {};
                if(storeResponse.length>0)
                {
                    if(storeResponse[0].hasOwnProperty('inventoryId'))
                    {
                        inventoryObject['inventoryId'] = storeResponse[0].inventoryId;
                        inventoryObject['VarietyName'] = storeResponse[0].VarietyName;
                        inventoryObject['recordIndex'] = component.get("v.recordIndex");
                        component.set("v.existingInventoryObjct",inventoryObject);
                        var compEvent = component.getEvent("lookupInventory");
                        compEvent.setParams({"searchString" : component.get("v.existingInventoryObjct") });  
                        // fire the event  
                        compEvent.fire(); 
                    }
                   
                }
               
            }
            
        });
        // enqueue the Action  
        $A.enqueueAction(action);
    }
})