({
    helperMethod : function() {
        
    },
    fetchStockDetails : function(component)
    {
        var bucketId = component.get("v.bucketid");
        var dateFrom = component.get("v.fromDate");
        var dateTo = component.get("v.toDate");
        var action = component.get("c.fetchStockReject");  //
        action.setParams({ 
            'bucketId':bucketId,
            'dateFrom':dateFrom,
            'dateTo':dateTo
            
        }); 
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.isstockSpinner",false);
                component.set("v.stockinrecords",rows);
                //this.alertActionStatus('Success',"Stocks rejected successfully","success");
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
    selectedStockRecords : function(component, stocks)
    {
        var action = component.get("c.rejectRecords");  //
        action.setParams({ 
            'stocks':stocks,
        }); 
        // set a callBack    
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var checkbxHd = component.find("checkboxHd");
                checkbxHd.set("v.value",false);
                var rows = response.getReturnValue();
                component.set("v.isstockSpinner",false);
                this.alertActionStatus('Success',"Stocks rejected successfully","success");
				this.fetchStockDetails(component);
            }
            
            else if (state === "INCOMPLETE") 
            {
                console.log("Incomplete Error message: " + errors[0].message);
                component.set("v.error", errors[0].message);
                component.set("v.isstockSpinner",false);
                
            }
                else if (state === "ERROR") 
                {    
                    component.set("v.isstockSpinner",false);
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