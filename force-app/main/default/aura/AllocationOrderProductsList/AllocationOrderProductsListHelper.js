({
	getOrderProducts : function(component, runningFunction) 
    {
        console.log("YAAAAY");
		component.set("v.loadingSpinner",true);
        if(runningFunction == 'onLoad')
        {
          	console.log(runningFunction);
            var today = new Date();
            component.set('v.myDate', today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + today.getDate());
            
            var userAction = component.get("c.getCurrentUser"); // method in the apex class
            userAction.setCallback(this, function(a) {
                component.set("v.runningUser", a.getReturnValue()); // variable in the component
                component.set("v.selectedFarm", a.getReturnValue().Farm__c);
                var farmOpts = [];
                
                farmOpts.push(a.getReturnValue().Farm__c);
                
                component.set("v.farmOptions", farmOpts);
                
                this.getOrderProductsList(component,'Unallocated');
                
                
            });
            $A.enqueueAction(userAction);
        }
        else
        {
              this.getOrderProductsList(component,'Unallocated');
             
        }
        
    
     
	}, 
    getOrderProductsList: function(component,status) 
    {
        var action = component.get("c.getUnallocatedOrders"); 
        console.log("222222");
        console.log(component.get("v.myDate"));
       
        console.log(component.get("v.selectedFarm"));
        
        action.setParams({ 
            'selectedDate': component.get("v.myDate"),
            'selectedFarm': component.get("v.selectedFarm"),
            'status':status
        }); 
        
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                
                this.getOrderProductsAllocatedList(component,'Allocated');
                var storeResponse = response.getReturnValue();
                
                console.log("UUUUUUUU");
                console.log(storeResponse.length);                
                var myOrders =[];                
                for ( var key in storeResponse ) {
                    myOrders.push({accountName:key, value:storeResponse[key]});
                }  
                component.set("v.orderProductsListMap", myOrders);
                component.set("v.information",'');                      
                
                if(myOrders.length == 0)
                {
                    var formattedDate = component.get("v.myDate"); 
                    formattedDate = new Date(formattedDate);
                    
                    //console.log(new Date(d.setHours(0,0,0,0)));
                    var monthNames = ["January","February","March","April","May","June","July","August","September","October","November","December"];
                    
                    component.set("v.information",'There are no orders to be allocated for - '+ formattedDate.getDate()+' '+monthNames[formattedDate.getMonth()]+', '+formattedDate.getFullYear());     
                }               
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
                else if (state === "ERROR") 
                {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
    },
    getOrderProductsAllocatedList: function(component,status) 
    {
        var action = component.get("c.getUnallocatedOrders"); 
       
        action.setParams({ 
            'selectedDate': component.get("v.myDate"),
            'selectedFarm': component.get("v.selectedFarm"),
            'status':status
        }); 
        
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                component.set("v.loadingSpinner",false);
                var storeResponse = response.getReturnValue();
                      
                var myOrders =[];                
                for ( var key in storeResponse ) {
                    myOrders.push({accountName:key, value:storeResponse[key]});
                }  
                component.set("v.allocatedOrderProductsListMap", myOrders);
                   
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
                else if (state === "ERROR") 
                {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
    },
    selectedOrderProductRecords : function(component, orderprods,orderprodMap)
    {
        var action = component.get("c.updateOrderProducts");  //
         action.setParams({ 
             'orderProds':orderprods,
             'selectedFarm': component.get("v.selectedFarm"),
             'selectedDate': component.get("v.myDate"),
             'OrderProdMap':JSON.stringify(orderprodMap)
             
        }); 
          // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.alertActionStatus('Success',"Order allocated successfully","success");
               this.getOrderProductsList(component);
               this.getOrderProductsAllocatedList(component);
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
            else if (state === "ERROR") 
            {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            this.alertActionStatus('Error',errors[0].message,"error");
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
    },
    
    getTheSelectedOrderProduct: function(component, mycurrentId) 
    {        
        var action = component.get("c.selectedOrder");  //
         action.setParams({ 
            'currentId': mycurrentId
        }); 
          // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var storeResponse = response.getReturnValue();
                console.log("Order Success");
                console.log(storeResponse);                
               
                if(!$A.util.isEmpty(storeResponse) && !$A.util.isUndefined(storeResponse))
                {                    
                    component.set("v.currentOrderProduct", storeResponse);  
                    component.set("v.requiredQuantity", storeResponse.Allocation_Remaining_Qty__c)
                    //component.set('v.showStockInList', true);  
                    component.set("v.totalAllocatedQuantity", 0);
                    component.set("v.selectedOrderAccountname", storeResponse.Order__r.Account__r.Name);
                     component.set("v.selectedOrdername",storeResponse.Name);
                     this.getStockIn(component, storeResponse.Productid__c, storeResponse.Allocation_Remaining_Qty__c);
                }                   
                else if(state == "ERROR"){
                    component.set("v.error",'Error retrieving the selected order');                
                }
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
                else if (state === "ERROR") 
                {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
        
        
    }, 
    
    getStockIn: function(component, productId, requiredQuantity) 
    {         
       
         var action = component.get("c.getCurrentStockOrders"); 
        console.log('STOCK IIN');
        //console.log(component.get("v.selectedFarm"));
        console.log(requiredQuantity);
        action.setParams({ 
            'selectedDate': component.get("v.myDate"),
            'selectedFarm': component.get("v.selectedFarm"), 
            'productId': productId, 
            'requiredAmount': requiredQuantity
        }); 
        
          // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {    
                component.set('v.showStockInList', true);             
                var storeResponse = response.getReturnValue();      
                
                 var stockInMap = [];
                var sList = [];
                 var allocatedQty=0;
                
                for(var key in storeResponse)
                {
                    stockInMap.push({value:storeResponse[key], key:key});
                    
                    for(var x in storeResponse[key] )
                    {
                          sList.push(storeResponse[key][x]);
                    }
                  
                }
                
                component.set("v.stockInList", stockInMap); 
                
                
                
                for(var s in sList)
                {
                    allocatedQty += sList[s].New_Allocation__c;
                }
                
                  component.set("v.totalAllocatedQuantity", allocatedQty);
                
                if(storeResponse.length == 0)
                {
                      component.set("v.modalInformation",'There is no stock to allocate. '); 
                      var allocationBtn = component.find("finishAllocationButton");
                     allocationBtn.set("v.disabled", true);   
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "No Stock!",
                        "message": "There is no stock to allocate.", 
                        "type": "error"
                    });
                    toastEvent.fire();
                }
                
                if(!$A.util.isEmpty(storeResponse) && !$A.util.isUndefined(storeResponse))
                {
                      console.log('SUCCCESSS SSSSS  ');
                     console.log(storeResponse);      
                    
                }                   
                else if(state == "ERROR"){
                    component.set("v.error", "Error in fetching the Stock In");
                    alert('Error in calling server side action');
                }
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
                else if (state === "ERROR") 
                {                
                    console.log(' EEEEEEEEEEEEEEEEEEEEE    ERROR');
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
        
    },
    
    finishAllocation: function(component) 
    { 
        var sList = [];
        var xList = component.get("v.stockInList");
        
            for(var key in xList)
            {
                for(var x in xList[key] )
                {
                    for(var y in xList[key][x] )
                    {
                        if(typeof  xList[key][x][y]  == 'object')
                        {
                            sList.push( xList[key][x][y]);
                        }
                          
                    }
                }
            }
         var action = component.get("c.updateOrders"); 
       
        action.setParams({ 
            'selectedOrder': component.get("v.currentOrderProduct"),
            'currentStock':sList, 
            'newAllocatedQty': component.get("v.totalAllocatedQuantity")
        }); 
        
          // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {            
                 //console.log('DDDDDDDDDDDDDDDDDDDDDDD');
                var storeResponse = response.getReturnValue();                
                if(!$A.util.isEmpty(storeResponse) && !$A.util.isUndefined(storeResponse))
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "The record has been updated successfully.", 
                        "type": "success"
                    });
                    toastEvent.fire();
                    component.set("v.showStockInList", false);
                    
                    this.getOrderProducts(component, "finishedAllocating");
                    
                    //$A.get('e.force:refreshView').fire();
                }                   
                else if(state == "ERROR"){
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "Error in fetching the Stock In.", 
                        "type": "error"
                    });
                    toastEvent.fire();
                    component.set("v.error", "Error in fetching the Stock In.");
                    alert('Error in calling server side action');
                }
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
                else if (state === "ERROR") 
                {                
                    console.log(' EEEEEEEEEEEEEEEEEEEEE    ERROR');
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);    
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
            
        });
      // enqueue the Action  
        $A.enqueueAction(action);
        
    }, 
    
    
    sendEmailShortfall : function(component)
    {
        var orderprod=component.get("v.orderproductshortfall");
        var emailmessage = component.get("v.shortfallmessage");
        var shortfallqty = component.get("v.shortfallqty");
        var action = component.get("c.sendEmailForShortFall"); 
        action.setParams({ 
            'orderProds': orderprod,
            'message' : emailmessage,
            'shortfallQty': shortfallqty
        }); 
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var records = response.getReturnValue();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Email!",
                    "message": "Email sent successfully", 
                    "type": "success"
                });
                toastEvent.fire();
                component.set("v.showShortfall",false);
            }
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
            else if (state === "ERROR") 
            {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
        })
		$A.enqueueAction(action);
            
    },
    sendEmailRollOver : function(component)
    {
        var orderprod=component.get("v.orderproductshortfall");
        var emailmessage = component.get("v.rollovermessage");
        var qty=component.get("v.stemqty");
        var deliverydat = component.get("v.deliverydate");
        var action = component.get("c.sendEmailForRollover"); 
        action.setParams({ 
            'orderProds': orderprod,
            'message' : emailmessage,
            "deliverydate":deliverydat,
            "expectedQty": qty
        }); 
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var records = response.getReturnValue();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Email!",
                    "message": "Email sent successfully", 
                    "type": "success"
                });
                toastEvent.fire();
                component.set("v.showRollOver",true);
            }
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                
            }
            else if (state === "ERROR") 
            {       
                    var errors = response.getError();
                    console.log(errors);
                    if (errors) {
                        if (errors[0] && errors[0].message) 
                        {
                            console.log("Error message: " + errors[0].message);
                            
                            component.set("v.error", errors[0].message);
                            
                        }
                    } else {
                        console.log("Unknown error");
                        component.set("v.error", 'Unknown Error. Kindly consult the System Administrator for further assistance.');
                    }                
                }
        })
		$A.enqueueAction(action);
            
    },
    cutbackStock : function(component,orderproduct)
    {
        console.log(orderproduct.Productid__c );
        var action = component.get('c.getCutback');
        action.setParams({"Productid":orderproduct.Productid__c,"varietyName":orderproduct.Name});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                console.log(orderproduct.Farm_Quantity__c);
                var rows = response.getReturnValue();
                var checkQty=0;
                console.log(rows);
                var remainingQty = orderproduct.Farm_Quantity__c;
                let custQty = 0;
                let lastTotalIndex;
                let lastTotal;
                for(var x in rows )
                {
                    custQty = custQty + rows[x]['Quantity__c'];
                    if(custQty > 0)
                    {
                        if(custQty < orderproduct.Allocation_Remaining_Qty__c)
                        {
                            rows[x].New_Allocation__c = rows[x]['Quantity__c'];
                            rows[x].Remaining_Allocated_Quantity__c = rows[x]['Quantity__c'] - rows[x].Remaining_Allocated_Quantity__c;
                            console.log(custQty);
                            lastTotalIndex = x;
                            lastTotal = custQty;
                        }
                        else
                        {
                            if(lastTotalIndex)
                            {
                                if(rows[parseInt(lastTotalIndex)+1].hasOwnProperty("New_Allocation__c"))
                                {
                                    rows[parseInt(lastTotalIndex)+1].New_Allocation__c = orderproduct.Allocation_Remaining_Qty__c - lastTotal;
                                    rows[parseInt(lastTotalIndex)+1].Remaining_Allocated_Quantity__c = rows[parseInt(lastTotalIndex)+1]['Quantity__c'] - (orderproduct.Allocation_Remaining_Qty__c - lastTotal);  
                                }
                                break;
                            }
                            else
                            {
                                if(orderproduct.Allocation_Remaining_Qty__c < custQty)
                                {
                                    rows[x].New_Allocation__c = orderproduct.Allocation_Remaining_Qty__c;
                                    rows[x].Remaining_Allocated_Quantity__c = rows[x]['Quantity__c'] - orderproduct.Allocation_Remaining_Qty__c;
                                    break;
                                }
                                if(orderproduct.Allocation_Remaining_Qty__c == custQty)
                                {
                                    rows[x].New_Allocation__c = orderproduct.Allocation_Remaining_Qty__c;
                                    rows[x].Remaining_Allocated_Quantity__c = rows[x]['Quantity__c'] - orderproduct.Allocation_Remaining_Qty__c;
                                    break;
                                }
                            }
                            
                        }
                    }
                }
                component.set("v.stockins",rows);
                component.set("v.cutbackLoadingSpin",false);
                /*var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'message' : 'Comment has been updated successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); */
               
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    allocateCutBackBuckets : function(component)
    {
        console.log(component.get("v.stockins"));
        console.log(component.get("v.orderproductCutback"));
        var action = component.get('c.updateBuckets');
        action.setParams({"Stockins":component.get("v.stockins"),"orderprod":component.get("v.orderproductCutback")});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
                var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'message' : 'Cut back variety updated successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); 
                component.set("v.cutbackLoadingSpin",false);
                component.set("v.showCutback",false);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                this.alertActionStatus("Error",message,"error");
                
            }
            
        }))
        $A.enqueueAction(action);
    },
    createTeamMember: function(component)
    {
        console.log(component.get("v.OrderTeamRecordUpdate"));
        var action = component.get('c.createOrderTeam');
        action.setParams({"orderRecord":component.get("v.OrderTeamRecordUpdate")});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.alertActionStatus("Success!!","Team created sucessfully","success");
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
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
    },
    

})