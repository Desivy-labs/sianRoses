({
	myAction : function(component, event, helper) {
		
	},
    init : function(component, event, helper) {
        
        helper.getOpportunity(component);
        
	},
    handleComponentEvent : function(component, event, helper) {
         var selectedAccountGetFromEvent = event.getParam("OrderInfo");
	}, 
})