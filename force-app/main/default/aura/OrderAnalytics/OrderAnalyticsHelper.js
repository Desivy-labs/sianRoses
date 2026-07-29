({
	helperMethod : function() {

	},
	getOrdersHelper : function(component) {

		var ordersFromApex = component.get("c.getOrdersList");

		ordersFromApex.setCallback(this, $A.getCallback(function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var rows = response.getReturnValue();
			} else if (state === "ERROR") {
				var errors = response.getError();
				console.error(errors);
			}
		}))
		$A.enqueueAction(ordersFromApex);
	}
})