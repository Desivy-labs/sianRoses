({
	helperMethod : function() {
		
	},
    getOpportunity : function(component)
    {
        var recordId=component.get("v.recordId");
        var action = component.get('c.getOpportunity');
        action.setParams({"OppId":recordId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
			    var rows = response.getReturnValue();
                component.set("v.orderDetails.Account__c",rows.AccountId);
                component.set("v.orderDetails.Amount__c",rows.Amount);
                component.set("v.orderDetails.Consignment_Number__c",rows.Consignment_Number__c);
                component.set("v.orderDetails.Delivery_Date__c",rows.Delivery_Date__c);
                component.set("v.orderDetails.Opportunity__c",rows.Id);
                 component.set("v.orderDetails.OpportunityId__c",rows.Id);
                component.set("v.orderDetails.Name",rows.Name);
                component.set("v.orderDetails.Schedule__c",rows.Schedule__c);
                component.set("v.orderDetails.Frequency__c",rows.Frequency__c);
                component.set("v.orderDetails.Frequency_Option__c",rows.Frequency_Option__c);
                component.set("v.orderDetails.Lastcreateddayschedule__c",rows.Lastcreateddayschedule__c);
                component.set("v.orderDetails.Schedule_End_Date__c",rows.Schedule_End_Date__c);
                component.set("v.orderDetails.Schedule_Start_Date__c",rows.Schedule_Start_Date__c);
                //component.set("v.orderDetails.Special_Instruction__c");
                component.set("v.orderDetails.Status__c","Awaiting Farm confirmation");
                component.set("v.orderDetails.ProductId__c",rows.Product2Id);
                //component.set("v.orderDetails.Box_Type__c",rows.Box_Type__c);
  				component.set("v.orderDetails.Freight_Agent__c",rows.Freight_Agent__c);
                component.set("v.orderDetails.Type__c",rows.Type_of_Order__c);
                component.set("v.orderDetails.Shipping_Date__c",rows.Shipping_Date__c);
                component.set("v.orderDetails.PO_Number__c",rows.PO_Number__c);
                component.set("v.orderDetails.S_Number__c",rows.S_Number__c);
                component.set("v.orderDetails.Additional_Delivery_Information__c",rows.Additional_Delivery_Information__c);
                
                
                
                this.getOpportunityProduct(component);
                this.createOrder(component, rows.StageName);
                //console.log(rows);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
                
            
        }))
         $A.enqueueAction(action);
    },
    createOrder : function(component,stage)
    {
    	//console.log(component.get("v.orderDetails"));
        var order=component.get("v.orderDetails");
        var action = component.get('c.createOrder');
        action.setParams({"orderDetails":order});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                console.log(stage);
                var rows = response.getReturnValue();
                if(stage=='Ready for order')
                {
                    component.set("v.orderId",rows.Id);
                }
                else
                {
                    var alert=component.find("alertMessages");
                    alert.set("v.title", "Order status");
                    alert.set("v.severity", "error");
                    component.set("v.errorMessage",'Order is not ready for allocation to the farms. Change the stage to "Ready for order"');
                    this.alertActionStatus('Order status','Order is not ready for allocation to the farms. Change the stage to "Ready for order"','Error');
                }
                
                /*var compEvent = component.getEvent("orderEvents");
                compEvent.setParams({"OrderInfo" : rows}); 
                compEvent.fire();*/

                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }))
        $A.enqueueAction(action);
	},
    getOpportunityProduct: function(component)
    {
        var recordId=component.get("v.recordId");
        var action = component.get('c.getOpportunityProduct');
        action.setParams({"OpportunityId":recordId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var orig=component.get("v.originalOrder");
                
                var rows = response.getReturnValue();
                console.log(rows)
                var oppProdArry=[];
                for(var x in rows)
                {
                    var oppProds={};
                    for(var y in rows[x])
                    {
                        //console.log(y)
                        if(y=='Sleeve_Type__r')
                        {
                            oppProds['Sleeve_Type__c']=rows[x]['Sleeve_Type__c'];
                        }
                        else if(y=='Flower_Food__r')
                        { 
                            oppProds['Flower_Food__c']=rows[x]['Flower_Food__c'];
                        }
                        else if(y=='Tags__r')
                        { 
                            oppProds['Tags__c']=rows[x]['Tags__c'];
                        }
                        else if(y=='Box_Type__r')
                        { 
                            oppProds['Box_Type__c']=rows[x]['Box_Type__c'];
                        }
                        if(orig.hasOwnProperty(y))
                        {
                        	if(rows[x]['isRainbow__c'] || rows[x]['isMixed__c'])
                            {
                                console.log(rows[x]);
                                if(y=='Boxes__c')
                                {
                                    oppProds['Boxes__c']=null;
                                }
                                else
                                {
                                    oppProds[y]=rows[x][y]; 
                                }
                            }
                            else
                            {
                                oppProds[y]=rows[x][y];
                            }
                           
                        }
                        oppProds['Opportunity__c']=rows[x]['OpportunityId'];
                        oppProds['OpportunityId__c']=rows[x]['OpportunityId'];
                        oppProds['Opportunity_Product_Id__c']=rows[x]['Id'];
                        oppProds['Name']=rows[x].PricebookEntry.Product2.Name;
                        oppProds['Productid__c']=rows[x].Product2Id; 
                        oppProds['Product__c'] = rows[x].Product2Id;
                        //oppProds['Current_Stock__c']=rows[x].PricebookEntry.Product2.Current_Stock__c;
                        oppProds['Quantity__c']=rows[x]['Quantity'];
                        oppProds['UnitPrice__c']=rows[x]['UnitPrice'];
                        oppProds['Description__c'] = rows[x]['Description'];
                        oppProds['sobjectType']='Original_Order__c'; 
                        
                        
                        
                    }
                    oppProdArry.push(oppProds);
                }
                console.log(oppProdArry);
                component.set("v.originalOrderList",oppProdArry);
                this.createOriginalOrder(component,oppProdArry)
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
        }))
        $A.enqueueAction(action);
    },
    createOriginalOrder: function(component, originOrders)
    {
        var oppProds=component.get("v.originalOrderList");
        console.log(oppProds);
        var ordertype=component.get("v.orderDetails.Type__c")
        var action = component.get('c.createOriginalOrder');
        action.setParams({"originalDetails":oppProds,"orderType":ordertype});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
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