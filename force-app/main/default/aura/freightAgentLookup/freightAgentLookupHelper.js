({
	helperMethod : function() {
		
	},
    searchHelper : function(component,event,getInputkeyWord) {
	  // call the apex class method 
	 var AccountId = component.get("v.AccountId");
        console.log(AccountId);
        console.log(getInputkeyWord);
     var action = component.get("c.fetchFreightAgent");
      // set param to method  
        action.setParams({
            'searchKeyWord': getInputkeyWord,
            'AccountId': AccountId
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
    getOrder : function(cmp, event)
    {
        var recordId =cmp.get("v.OrderId");
        var OpportunityId =cmp.get("v.OpportunityId");
        
        var action = cmp.get('c.getOrder');
        action.setParams({"orderId":recordId,"OpportunityId":OpportunityId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
                cmp.set("v.AccountId", rows.Account__c);
                if(rows.hasOwnProperty('Freight_Agent__c'))
                {
                    cmp.set("v.freightDetails.Id",rows.Freight_Agent__c);
                    cmp.set("v.freightDetails.Freight_Agent__c",rows.Freight_Agent__r.Freight_Agent__c);
                    var compEvent = cmp.getEvent("freightAgentEvent");
                    compEvent.setParams({"objectDetails" : cmp.get("v.freightDetails") });  
                    // fire the event  
                    compEvent.fire();
                }
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
        
    }
})