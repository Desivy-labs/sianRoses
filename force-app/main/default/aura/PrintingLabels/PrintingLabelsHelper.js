({
    
    getRunningFunction : function(component, runningFunction) 
    {
        if(runningFunction == 'onLoad')
        {
            console.log(runningFunction);
            var today = new Date();
            component.set('v.myDate', today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + today.getDate());
            
            var userAction = component.get("c.getCurrentUser"); // method in the apex class
            userAction.setCallback(this, function(a) {
                component.set("v.runningUser", a.getReturnValue()); // variable in the component
                console.log("YAAAAY");
                console.log( a.getReturnValue().Farm__c);
                component.set("v.selectedFarm", a.getReturnValue().Farm__c);
                console.log(component.get("v.selectedFarm"));
                var farmOpts = [];
                
                farmOpts.push(a.getReturnValue().Farm__c);
                
                component.set("v.farmOptions", farmOpts);
                
                this.getOrderProducts(component); 
                
            });
            $A.enqueueAction(userAction);
        }
        else
        {
            this.getOrderProducts(component); 
        }
    }, 
    
    fetchOrderProds : function(component) 
    {
        var action = component.get("c.getOrdersToPrint"); 
        console.log(component.get("v.myDate"));
        console.log(component.get("v.selectedFarm"));
        
        action.setParams({ 
            'selectedDate': component.get("v.myDate"),
            'selectedFarm': component.get("v.selectedFarm"), 
            'selectedAccount': component.get("v.selectedAccount").Id
        }); 
        
        //https://salesforce.stackexchange.com/questions/217278/iterating-complex-map-in-lightning
        //
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                this.fetchOrderProds(component)
                var storeResponse = response.getReturnValue(); 
                console.log("UUUUUUUU");
                console.log(storeResponse);  
                //Map<String, Map<String, Map<String, list<Order_Product__c>>>>
                var myOrders =[];                
                for ( var key in storeResponse ) 
                {
                    console.log('Account');
                    console.log(key);
                    var individualElement ={};
                    individualElement.accountname = key;
                    individualElement.Value =[];
                    var innerMapObject =storeResponse[key];
                    
                    console.log(innerMapObject);
                    
                    Object.keys(innerMapObject).forEach(function(key2) 
                                                        {
                                                            
                                                            console.log('Order Type');
                                                            console.log(key2);
                                                            var innerIndivididualElement ={};
                                                            innerIndivididualElement.orderType = key2;
                                                            innerIndivididualElement.Value =[];
                                                            
                                                            var innerMapObject2 = innerMapObject[key2];
                                                            console.log(' innerMapObject2');
                                                            console.log(innerMapObject2);
                                                            
                                                            Object.keys(innerMapObject2).forEach(function(key3) 
                                                                                                 {
                                                                                                     console.log('Box No');                              
                                                                                                     console.log(key3);
                                                                                                     var innerIndivididualElement3 ={};
                                                                                                     innerIndivididualElement3.boxno = key3;
                                                                                                     innerIndivididualElement3.Value =innerMapObject2[key3];
                                                                                                     
                                                                                                     innerIndivididualElement.Value.push(innerIndivididualElement3);
                                                                                                 }); 
                                                            
                                                            individualElement.Value.push(innerIndivididualElement);
                                                            console.log('individualElement');                              
                                                            console.log(individualElement);
                                                        }); 
                    
                    myOrders.push(individualElement);                    
                }
                
                component.set("v.orderProductsListMap", myOrders);
                component.set("v.information",'');                   
                console.log(myOrders.length);     
                
                if(myOrders.length == 0)
                {
                    var formattedDate = component.get("v.myDate"); 
                    formattedDate = new Date(formattedDate);
                    var monthNames = ["January","February","March","April","May","June","July","August","September","October","November","December"];
                    component.set("v.information",'There are no orders to be printed for - '+ formattedDate.getDate()+' '+monthNames[formattedDate.getMonth()]+', '+formattedDate.getFullYear());     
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
    
    
    getTheSelectedOrder: function(component, selectedProductList, selectedProduct) 
    {
        console.log(" getTheSelectedOrderProductList selectedProductList");
        
        var action = component.get("c.generateQrCodePage");  //orderProductList
        action.setParams({ 
            'selectedOrderId': selectedProduct,
            'orderProductList': selectedProductList,
            'selectedDate': component.get("v.myDate"),
        }); 
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var storeResponse = response.getReturnValue();
                var labelPf = '/apex/ExportBoxLabel?qurl=component'; 
                labelPf += '&qrcode='+storeResponse;
                console.log(" getTheSelectedOrderProductList + Order Success");
                console.log(labelPf); 
                component.set("v.pdfUrl", labelPf);
                
                if(!$A.util.isEmpty(storeResponse) && !$A.util.isUndefined(storeResponse))
                {                    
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
    
    getOrderProducts : function(component)
    {
        var action = component.get("c.fetchOrderProduct");  //orderProductList
        action.setParams({ 
            'selectedDate': component.get("v.myDate"),
            'selectedFarm': component.get("v.selectedFarm"), 
            'selectedAccount': component.get("v.selectedAccount").Id
        });  
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
				var recordWrap = [];
                for(var accountName in rows)
                {
                    var records = {};
                    var AccountDetails = {};
                    records['Customer']=accountName;
                    var recordArray= [];
                    for(var detls in rows[accountName])
                    {
                        for(var typ in rows[accountName][detls])
                        {
                            console.log(typ)
                            console.log(rows[accountName][detls][typ])
                           
                            //records['OrderType']=typ;
                            var orderProd ={};                       
                            for(var uniqueDtls in rows[accountName][detls][typ])
                            {
                                var orderProdRecord = {};
                                orderProdRecord['UniqueDetails'] =uniqueDtls;
                                
                                orderProdRecord['OrderType'] =typ;
                                orderProdRecord['OrderProduct'] =rows[accountName][detls][typ][uniqueDtls];
                                recordArray.push(orderProdRecord);
                            } 
                        }
                         
                    }
                    records['Details'] = recordArray;
                    recordWrap.push(records);
                }
                console.log(recordWrap)
                component.set("v.orderProductsList",recordWrap)
                if(recordWrap.length == 0)
                {
                    var formattedDate = component.get("v.myDate"); 
                    formattedDate = new Date(formattedDate);
                    var monthNames = ["January","February","March","April","May","June","July","August","September","October","November","December"];
                    component.set("v.information",'There are no orders to be printed for - '+ formattedDate.getDate()+' '+monthNames[formattedDate.getMonth()]+', '+formattedDate.getFullYear());     
                }           
                console.log(rows);
               
            }
            else if (state === "INCOMPLETE") 
            {
                component.set("v.error", errors[0].message);
            }
            else if (state === "ERROR") 
            {       
                var errors = response.getError();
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
        $A.enqueueAction(action);
    },
    
    updateAdditionalDetails: function(component)
    {
        var action = component.get("c.updateOrderProducts");  //orderProductList
        action.setParams({ 
            'orderproducts': component.get("v.selectedOrderProductsList"),
        });  
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                this.alertActionStatus('Success',"Record Updated successfully","success");
                component.set("v.isAdditionalDetails",false);
            }
            else if (state === "INCOMPLETE") 
            {
                component.set("v.error", errors[0].message);
            }
                else if (state === "ERROR") 
                {       
                    var errors = response.getError();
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