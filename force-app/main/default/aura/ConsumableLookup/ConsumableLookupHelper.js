({
	helperMethod : function() {
		
	},
    searchHelper : function(component,event,getInputkeyWord) {
        // call the apex class method 
        var action = component.get("c.fetchConsumables");
        // set param to method  
        action.setParams({
            'searchKeyWord': getInputkeyWord,
            'ProdType': component.get("v.ProductType")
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
    populateConsumable : function(component,event)
    {
        var flwerId=component.get("v.flowerId");
        var flwerIds=component.get("v.flowerIds");
        console.log(flwerIds)
        if(flwerId!=null || flwerIds!=null)
        {
            var action = component.get("c.fetchConsumables");
            action.setParams({
                'flowerIds': flwerId,
                'flwrIds' : flwerIds
            });
            // set a callBack    
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    
                    var rows = response.getReturnValue();
                    console.log(rows)
                    component.set("v.flowerVariety",rows[0]);
                    
                    
                    var compEvent = component.getEvent("ComsumablesLookup");
                    compEvent.setParams({"searchString" : component.get("v.flowerVariety") });  
                    // fire the event  
                    compEvent.fire();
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