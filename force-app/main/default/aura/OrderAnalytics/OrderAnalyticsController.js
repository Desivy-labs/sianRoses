({
	myAction : function(component, event, helper) {

	},
	getOrdersButton : function(component, event, helper) {
		helper.getOrdersHelper(component);
	},
	generateChart : function(component, event, helper) {

		var action = component.get("c.getOrdersList");
		action
				.setCallback(
						this,
						function(response) {
							var state = response.getState();
							if (state === "SUCCESS") {
								var orders = response.getReturnValue();
								for (var index = 0; index < orders.length; index++) {
									var order = orders[index];
									if (order.Processing_Status__c === "Farm Confirmation") {
										order.processing_status = "1";
									} else if (order.Processing_Status__c === "Awaiting Grading") {
										order.processing_status = "2";
									} else if (order.Processing_Status__c === "In Grading") {
										order.processing_status = "3";
									} else if (order.Processing_Status__c === "Packed") {
										order.processing_status = "4";
									} else if (order.Processing_Status__c === "Awaiting Delivery") {
										order.processing_status = "5";
									} else if (order.Processing_Status__c === "Dispatched") {
										order.processing_status = "6";
									}
									orders[index] = order;
									// console.log(order)
								}
								console.log(orders)
								component.set("v.ordersList", orders);
							}
						});
		$A.enqueueAction(action);

	}
})