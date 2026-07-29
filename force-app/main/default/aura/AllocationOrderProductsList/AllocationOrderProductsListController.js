({
    doInit: function(component, event, helper) {      
        // Fetch the order list from the Apex controller   
        helper.getOrderProducts(component, "onLoad");
        //helper.getStockIn(component);
    }, 
    
    getInput:   function(component, event, helper)   
    {
        helper.getOrderProducts(component, "buttonClick");
    },
    
    onCheck : function(component, event, helper)
    {
        var records=event.getSource().get("v.name");
        console.log(records.stockIn.Id);
        records.allocatedQty = records.stockIn.Remaining_Allocated_Quantity__c;
        var test = component.find(records.stockIn.Id);
        console.log(test);
        //test.set("v.value",records.stockIn.Remaining_Allocated_Quantity__c);
        
        
    },
    addTeamPopup: function(component,event,helper)
    {
        var order = event.getSource().get("v.name");
        var orderId = [];
        var teamValue = [];
        if(Array.isArray(order))
        {
            for(var x in order)
            {
                console.log(order[x]['OrderId'])
                if(order[x].hasOwnProperty('orderproducts'))
                {
                    if(order[x]['orderproducts'].hasOwnProperty('Order__r'))
                    {
                        if(order[x]['orderproducts']['Order__r'].hasOwnProperty('Team__c'))
                        {
                            teamValue.push(order[x]['orderproducts']['Order__r']['Team__c']);
                        }
                    }
                }
                orderId.push(order[x]['OrderId']);
            }
        }
        else
        {
            if(order.hasOwnProperty('orderproducts'))
            {
                if(order['orderproducts'].hasOwnProperty('Order__r'))
                {
                    if(order['orderproducts']['Order__r'].hasOwnProperty('Team__c'))
                    {
                        teamValue.push(order['orderproducts']['Order__r']['Team__c']);
                    }
                }
            }
            orderId.push(order['OrderId']);
        }
        component.set("v.orderteam",teamValue[0])
        var orderRecord = component.get("v.OrderTeamRecordUpdate");
        orderRecord["Id"] = orderId[0];
        component.set("v.OrderTeamRecordUpdate",orderRecord);
        component.set("v.isAddTeamOption",true);
        
    },
    closeAddTeam:function(component,event,helper)
    {
        component.set("v.isAddTeamOption",false);
    },
    addOrderTeam:function(component,event,helper)
    {
        if(component.get("v.orderteam"))
        {
            var orderRecord = component.get("v.OrderTeamRecordUpdate");
            orderRecord["Team__c"] = component.get("v.orderteam");
            component.set("v.OrderTeamRecordUpdate",orderRecord);
            helper.createTeamMember(component);
        }
        else
        {
            helper.alertActionStatus('Error!',"Team is empty","error");
        }
        
        
    },
    
    
    allocateBuckets: function(component, event, helper) { 
        var ctarget = event.currentTarget;
        var id_str = ctarget.dataset.value;
        console.log(id_str);
        console.log(id_str);
        helper.getTheSelectedOrderProduct(component, id_str);
    }, 
    
    cancelPopup:function(component, event, helper) 
    {         
        component.set('v.showStockInList', false); 
        component.set("v.modalError",null); 
        component.set("v.modalInformation", null); 
        // $A.get('e.force:refreshView').fire();        
    },
    
    
    finishAllocatingBuckets:  function(component, event, helper)  
    {
        console.log('AAAAAAAAAAAAAAAAAAAA');
        helper.finishAllocation(component);
    },
    
    calculateTotal: function(component, event, helper)  
    {
        var allocationBtn = component.find("finishAllocationButton");
        var currentStockInList=component.get("v.stockInList");
        var orderQty = component.get("v.requiredQuantity");
        
        var allocatedQty=0;
        for(var s in currentStockInList)
        {
            if(currentStockInList[s].New_Allocation__c !=null)
            {
                allocatedQty += currentStockInList[s].New_Allocation__c;
            }
        }
        
        if(allocatedQty > orderQty)
        {
            component.set('v.modalError', 'Allocated qty cannot be more than order qty');
            allocationBtn.set("v.disabled", true);            
        }
        else
        {
            component.set('v.modalError', '');
            allocationBtn.set("v.disabled", false);
        }
        
        var remainingQty = 0;
        
        remainingQty = orderQty - allocatedQty; 
        
        component.set("v.totalAllocatedQuantity", allocatedQty);
        
        component.set("v.totalRemainingAllocatedQuantity", remainingQty);
        
        
    },
    //New ammendment
    emailShortfall : function(component, event, helper)
    {
        var record = event.getSource().get("v.value");
        console.log(record.Allocation_Remaining_Qty__c)
        
        component.set("v.orderproductshortfall", record);
        component.set("v.showShortfall",true);
        
        /* else
        {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Shortfall!",
                "message": "There no shortfalls to be emailed", 
                "type": "info"
            });
            toastEvent.fire();
        }*/
            
        },
    submitEmail : function(component, event, helper)
    {
        var emailmessage = component.get("v.shortfallmessage");
        var shortfallqty = component.get("v.shortfallqty");
        if(emailmessage!='' && shortfallqty!='')
        {
            helper.sendEmailShortfall(component);
        }
        else
        {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "No Message!",
                "message": "Either message or quantity is blank", 
                "type": "info"
            });
            toastEvent.fire();
        }
        
    },
    closeModel : function(component,event,helper)
    {
        component.set("v.showCutback",false);
        component.set("v.showShortfall",false);
        component.set("v.showRollOver",false)
    },
    cutbackVariety : function(component,event,helper)
    {
        component.set("v.stockins",null)
        component.set("v.allocatedQty",0)
        var orderProduct = event.getSource().get("v.value");
        component.set("v.orderproductCutback",orderProduct);
        for(var x in orderProduct)
        {
            console.log(x+' '+orderProduct[x]);
        }
        if(parseInt(orderProduct.Allocation_Remaining_Qty__c) >0)
        {
            component.set("v.unallocatedqty",orderProduct.Allocation_Remaining_Qty__c);
            component.set("v.cutbackLoadingSpin",true);
            helper.cutbackStock(component,orderProduct); 
            
            component.set("v.showCutback",true);
            
        }
        else
        {
            orderProduct.Allocation_Remaining_Qty__c = orderProduct.Allocated_Quantity__c;
            component.set("v.unallocatedqty",orderProduct.Allocation_Remaining_Qty__c);
            component.set("v.allocatedQty",orderProduct.Allocation_Remaining_Qty__c);
            component.set("v.cutbackLoadingSpin",true);
            helper.cutbackStock(component,orderProduct); 
            component.set("v.showCutback",true);
            //helper.alertActionStatus("Error","Order was fully allocated. Allocated quantity "+orderProduct.Allocated_Quantity__c,"error");
        }
       
    },
    updateCutbackQty : function(component,event,helper)
    {
        var qty=event.getSource().get("v.value");
        var allctqty=component.get("v.allocatedQty");
        var totalallocation =0;
        //parseInt(qty)+allctqty;
        var cutbckqty=component.find('cutbackqty');
        console.log(cutbckqty.length);
        if(cutbckqty.length>1)
        {
            for(var x in cutbckqty)
            {
                totalallocation +=parseInt(cutbckqty[x].get("v.value"));
                console.log(cutbckqty[x].get("v.value"))
            }
        }
        else
        {
            totalallocation = parseInt(cutbckqty.get("v.value"))
        }
        
        component.set("v.allocatedQty",isNaN(totalallocation) ? 0 : totalallocation);
    },
    submitCutBack : function(component,event,helper)
    {
        component.set("v.cutbackLoadingSpin",true);
        helper.allocateCutBackBuckets(component);
    },
    rollOverVariety : function(component,event,helper)
    {
        var record=event.getSource().get("v.value");
        component.set("v.orderproductshortfall",record);
        component.set("v.stemqty",record.Allocation_Remaining_Qty__c);
        component.set("v.showRollOver",true);
    },
    submitRollOver:function(component,event,helper)
    {
        helper.sendEmailRollOver(component);
    },
    //Select option
    checkboxSelect: function(component, event, helper) 
    {
        // get the selected checkbox value  
        var selectedRec = event.getSource().get("v.value");
        // get the selectedCount attrbute value(default is 0) for add/less numbers. 
        var getSelectedNumber = component.get("v.selectedCount");
        // check, if selected checkbox value is true then increment getSelectedNumber with 1 
        // else Decrement the getSelectedNumber with 1     
        if (selectedRec == true) {
            getSelectedNumber++;
        } else {
            getSelectedNumber--;
        }
        // set the actual value on selectedCount attribute to show on header part. 
        component.set("v.selectedCount", getSelectedNumber);
    },
    checkboxSelectAllocated: function(component, event, helper) 
    {
        // get the selected checkbox value  
        var selectedRec = event.getSource().get("v.value");
        // get the selectedCount attrbute value(default is 0) for add/less numbers. 
        var getSelectedNumber = component.get("v.selectedCount");
        // check, if selected checkbox value is true then increment getSelectedNumber with 1 
        // else Decrement the getSelectedNumber with 1     
        if (selectedRec == true) {
            getSelectedNumber++;
        } else {
            getSelectedNumber--;
        }
        // set the actual value on selectedCount attribute to show on header part. 
        component.set("v.selectedCount", getSelectedNumber);
    },
    // For select all Checkboxes 
    selectAll: function(component, event, helper) 
    {
        //get the header checkbox value  
        var selectedHeaderCheck = event.getSource().get("v.value");
        // get all checkbox on table with "boxPack" aura id (all iterate value have same Id)
        // return the List of all checkboxs element 
        var getAllId = component.find("boxPack");
        // If the local ID is unique[in single record case], find() returns the component. not array   
        if(! Array.isArray(getAllId)){
            if(selectedHeaderCheck == true){ 
                component.find("boxPack").set("v.value", true);
                component.set("v.selectedCount", 1);
            }else{
                component.find("boxPack").set("v.value", false);
                component.set("v.selectedCount", 0);
            }
        }else{
            // check if select all (header checkbox) is true then true all checkboxes on table in a for loop  
            // and set the all selected checkbox length in selectedCount attribute.
            // if value is false then make all checkboxes false in else part with play for loop 
            // and select count as 0 
            if (selectedHeaderCheck == true) {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", true);
                    component.set("v.selectedCount", getAllId.length);
                }
            } else {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", false);
                    component.set("v.selectedCount", 0);
                }
            } 
        }  
    },
    selectedOrderProducts : function(component, event, helper)
    {
        var orderprod = [];
        var orderprodMap = [];
        // get all checkboxes 
        var getAllId = component.find("boxPack");
        
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                
                orderprod.push(getAllId.get("v.text"));
                orderprodMap.push(getAllId.get("v.name"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) 
                {
                    orderprod.push(getAllId[i].get("v.text"));
                    orderprodMap.push(getAllId[i].get("v.name"));
                }
            }
        } 
        console.log(JSON.stringify(orderprodMap));
        if(orderprod.length>0)
        {
            var orderProductsListMap = component.get("v.orderProductsListMap");
            console.log(JSON.stringify(orderProductsListMap));
            var listofOrderProducts=[];
            for(var x in orderProductsListMap)
            {
                for(var z in orderProductsListMap[x].value)
                {
                    if(orderprod.indexOf(orderProductsListMap[x].value[z].Id)>-1)
                    {
                        listofOrderProducts.push(orderProductsListMap[x].value[z])
                    }
                }
            }
            console.log(orderprodMap);
            helper.selectedOrderProductRecords(component,orderprod,orderprodMap)
        }
    },
    selectedOrderProductsAllocated : function(component, event, helper)
    {
        var orderprod = [];
        var orderprodMap = [];
        // get all checkboxes 
        var getAllId = component.find("boxPackAllocated");
        
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                
                orderprod.push(getAllId.get("v.text"));
                orderprodMap.push(getAllId.get("v.name"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) 
                {
                    orderprod.push(getAllId[i].get("v.text"));
                    orderprodMap.push(getAllId[i].get("v.name"));
                }
            }
        } 
        console.log(JSON.stringify(orderprodMap));
        if(orderprod.length>0)
        {
            
            helper.selectedOrderProductRecords(component,orderprod,orderprodMap)
        }
    },
    /*autoAllocateBuckets: function(component, event, helper) { 
        
        var currentStockInList=component.get("v.stockInList");
        var orderQty = component.get("v.requiredQuantity");        
        var allocatedQty=0;        
        var newQty = component.find("currentStockid");
        console.log("AUTO ALLOCATE");
        console.log(currentStockInList.length);
        
        if ($A.util.isArray(newQty)) 
        {
            console.log("99999");
            newQty.forEach(newQty => 
                           {
                               console.log(" 11111111111111");
                           })
                           }
                               console.log(newQtylength);
                               for(var s in currentStockInList)
                               {   
                               console.log("AUTO ALLOCATE 222");
                               console.log(s);            
                               if( allocatedQty < orderQty) 
                               {
                               if(currentStockInList[s].Remaining_Allocated_Quantity__c !=null)
                               {
                               console.log("WWWWWWWWWWWWWWWW");
                               console.log(newQty[s].get("v.labelClass"))
                               if(currentStockInList[s].Id ==  newQty[s].get("v.labelClass") )
                               {
                               var remQty = orderQty - allocatedQty;
                               var updatedValueAllocatedQty;
                               if( remQty >= currentStockInList[s].Remaining_Allocated_Quantity__c)
                               {
                               newQty[s].set("v.value", currentStockInList[s].Remaining_Allocated_Quantity__c);
                               updatedValueAllocatedQty = currentStockInList[s].Remaining_Allocated_Quantity__c;
                           }
                               else
                               {
                               newQty[s].set("v.value", remQty);
                               updatedValueAllocatedQty = remQty;
                           }
                               
                           } 
                               allocatedQty += updatedValueAllocatedQty;
                           }
                           }
                           }
                               component.set("v.totalAllocatedQuantity", allocatedQty);  
                               component.set("v.totalRemainingAllocatedQuantity", orderQty-allocatedQty);
                               
                               var toastEvent = $A.get("e.force:showToast");
                               toastEvent.setParams({
                               "title": "Complete!",
                               "message": "Auto allocation done successfully.", 
                               "type": "info"
                           });
            toastEvent.fire();
        }, */   
    
    
})