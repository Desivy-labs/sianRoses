({
	helperMethod : function() {
		
	},
    searchHelper : function(component,event,getInputkeyWord) {
        // call the apex class method 
        var action = component.get("c.fetchGreenhouse");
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
    existingGreen : function(component,event)
    {
        var grnhse = component.get("v.greenhse");
        var action = component.get("c.fetchGreenhouse");
        action.setParams({
            'searchKeyWord': grnhse
        });   
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                var greenhouseObject = {};
                if(storeResponse.length>0)
                {
                    if(storeResponse[0].hasOwnProperty('Id'))
                    {
                        greenhouseObject['Id'] = storeResponse[0].Id;
                        greenhouseObject['Name'] = storeResponse[0].Name;
                        greenhouseObject['recordIndex'] = component.get("v.recordIndex");
                        component.set("v.existingGreenhouseObjct",greenhouseObject);
                        var compEvent = component.getEvent("lookupGreenhouse");
                        compEvent.setParams({"searchString" : component.get("v.existingGreenhouseObjct") });  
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