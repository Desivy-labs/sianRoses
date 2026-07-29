({
	helperMethod : function() {
		
	},
    getFulfilledBoxesPerFarm : function(component) {
         var selectedFarm = component.get("v.selectedFarm");
          var currentDate=component.get('v.dateDelivery'); 
        console.log('Current Date :',currentDate);
        console.log('The selected farm is =====>',selectedFarm);
        var action = component.get("c.getFulfilledBoxesPerFarm");
         action.setParams({ "selectedFarm" : selectedFarm,"deliveryDate" :currentDate});

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var sumBoxes = response.getReturnValue();
                component.set("v.sumBoxes", sumBoxes);
                console.log('This are the fully confirmed boxes ======>',sumBoxes);
            } else {
                console.log("Error occurred: " + response.getError());
            }
        });

        $A.enqueueAction(action);
    },
    getConfirmedBoxesPerFarm : function(component) {
         var currentDate=component.get('v.dateDelivery');
         var selectedFarm = component.get("v.selectedFarm");
        console.log('The selected farm is =====>',selectedFarm);
        var action = component.get("c.getConfirmedBoxes");
        action.setParams({ "selectedFarm" : selectedFarm,"deliveryDate" :currentDate});

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var confirmedBoxes = response.getReturnValue();
                component.set("v.confirmedBoxes", confirmedBoxes);
                console.log('This are the confirmed confirmed boxes ======>',confirmedBoxes);
            } else {
                console.log("Error occurred: " + response.getError());
            }
        });

        $A.enqueueAction(action);
    },
    rainbowOrder : function(component, records)
    {
        var allorders=component.get("v.rainbowOverView");
        var mixedRecords2 = [];
        if(allorders.length>0)
        {
            for(var m in allorders)
            {
                console.log(m+' '+JSON.stringify(allorders[m]))
                var varietyRecords = {};
                var recrds = JSON.parse(JSON.stringify(allorders[m]));
                for(var v in recrds)
                {
                    varietyRecords[v]=allorders[m][v];
                }
                mixedRecords2.push(varietyRecords)
                console.log(mixedRecords2);
            } 
        }
        if(records.length>0)
        {
            
            var combbuncherPerVariety = {};
            for(var c in records)
            {
                for(var v in records[c])
                {
                    combbuncherPerVariety[v]=records[c][v];
                }
            }
            mixedRecords2.push(combbuncherPerVariety);
        }
        console.log(mixedRecords2);
    	component.set("v.rainbowOverView",mixedRecords2);
	},
    updateOrderProductComment : function(component, event)
    {
        var orderprd=component.get("v.orderproductRecord");
       
        orderprd['Comments__c']=component.get("v.orderProdComment");
        
       
        var action = component.get('c.updateOrderProductComment');
        action.setParams({"orderProd":orderprd});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'message' : 'Comment has been updated successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); 
                var rows = response.getReturnValue();
                console.log(rows)
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    updateReminderDate : function(component,event)
    {
        var orderprd=component.get("v.orderproductRecord");
        orderprd['Reminder_Date__c']=component.get("v.reminderDate");
        var action = component.get('c.updateOrderProductComment');
        action.setParams({"orderProd":orderprd});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'message' : 'Reminder date has been updated successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); 
                var rows = response.getReturnValue();
                console.log(rows)
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    updateConfirmedOrders :  function(component, event,orderprod)
    {
        var currentDate=component.get('v.dateDelivery');
        var endCurrentDate = component.get('v.endDateDelivery');
        var action = component.get('c.updateOrderProducts');
        action.setParams({"orderProds":orderprod,"currentDate":currentDate,"enddate":endCurrentDate,"ConfirmStatus":'RECONFIRMED'});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.alertActionStatus('Confirmated Order Update',"Orders updated successfully",'success');
               
                component.set("v.tabId","updateConfirmedOrders");
                 this.updateOrderProductWithConsumables(component,orderprod);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    updateSelectedOrdersHelper : function(component, event,orderprodId)
    {
        var currentDate=component.get('v.dateDelivery');
        var endCurrentDate = component.get('v.endDateDelivery');
		var wrapOrderProd=component.get("v.orderproductListOverview");
        //console.log(orderprodId)
        
        var orderProds=[];
       
       
        for(var x in wrapOrderProd )
        {
            
            for(var y in wrapOrderProd[x].orderProdRec)
            {
                 for(var i in orderprodId)
                 {
                    if(wrapOrderProd[x].orderProdRec[y].orderProduct.Id == orderprodId[i])
                    {
                         console.log(wrapOrderProd[x].orderProdRec[y].orderProduct)
                        orderProds.push(wrapOrderProd[x].orderProdRec[y].orderProduct);
                    }
                 }
                
            }
           
        }
        var action = component.get('c.updateOrderProducts');
        action.setParams({"orderProds":orderProds,"currentDate":currentDate,"enddate":endCurrentDate,"ConfirmStatus":'confirmed'});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                
                var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'title' : 'Orders Confirmation', 
                    'message' : 'Orders confirmed successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); 
                component.set("v.OrderConfirmationspinner",false);
                component.set("v.tabId","ConfirmedOrders");
                this.updateOrderProductWithConsumables(component,orderProds);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    
    searchByDate : function(component)
    {
        var currentDate=component.get('v.dateDelivery');
        var endCurrentDate = component.get('v.endDateDelivery');
       console.log(component.get("v.orderproductList"));
        var action = component.get('c.getOrderProductPerFarm');
        var OrderId = component.get("v.urlorderId")
        var Accountname = component.get("v.accountName");
        action.setParams({"currentDate":currentDate,"enddate":endCurrentDate,"OrderId":OrderId,"accountName":Accountname});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") 
            {
                component.set("v.orderproductList",null);
                var rows = response.getReturnValue();
                console.log(rows);
                this.populateListOrderProduct(component,rows);
                component.set("v.openAwaitingSpinner",false);
                if(rows.length==0 )
                {
                    component.set("v.showRecordNoRecords",true);
                     var records=component.find("showRecords");
                    //$A.util.addClass(records, 'hide');
                }
                else
                {
                     component.set("v.showRecordNoRecords",false);
                }
              
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
         }));
        $A.enqueueAction(action);
    },
    fetchmixedRainbowUpdate : function(component)
    {
        var orderproductRecord = component.get("v.orderproductRecord");
        var deliveryDate =component.get('v.dateDelivery');
        var action = component.get('c.fetchMixedRainbowRecords');
        action.setParams({"opportunityId":orderproductRecord.Opportunity__c,"OrderId":orderproductRecord.Order__c,"NumberOfBoxesId":orderproductRecord.Number_Of_Boxes__c,"DeliveryDate":deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                var mixedRecordArray= [];
                var rainbowRecordArray= [];
                console.log(rows);
                for(var x in rows)
                {
                    component.set("v.mixedRainbowBoxNo",rows[x]['boxes']);
                    var rainbowArray = [];
                    var rainbowObj = {};
                    for(var y in rows[x]['mixedRainbowRecords'])
                    {
                        var objRecrd = {}                    
                        objRecrd['Name'] = rows[x]['mixedRainbowRecords'][y]['flowerVrty']['Name'];
                        objRecrd['Farm_Quantity__c'] = rows[x]['mixedRainbowRecords'][y]['orderProduct']['Farm_Quantity__c'];
                        objRecrd['Bunching__c'] = rows[x]['mixedRainbowRecords'][y]['orderProduct']['Bunching__c'];
                        objRecrd['Pack_rates__c'] = rows[x]['mixedRainbowRecords'][y]['orderProduct']['Pack_rates__c'];
                        objRecrd['Flower_Code__c'] = rows[x]['mixedRainbowRecords'][y]['flowerVrty']['Flower_Code__c'];
                        objRecrd['Product__c'] = rows[x]['mixedRainbowRecords'][y]['flowerVrty']['Product__c'];
                        objRecrd['Id'] = rows[x]['mixedRainbowRecords'][y]['flowerVrty']['Id'];
                        objRecrd['Farms__c'] = rows[x]['mixedRainbowRecords'][y]['flowerVrty']['Farms__c'];
                        objRecrd['OrderProductId'] = rows[x]['mixedRainbowRecords'][y]['orderProduct']['Id'];
                        objRecrd['NumberBoxId'] = rows[x]['mixedRainbowRecords'][y]['orderProduct']['Number_Of_Boxes__c'];
                        if(rows[x]['selectedType'].includes('Mixed'))
                        {
                            var varietyObj = {}
                            varietyObj['flowerVrty'] = objRecrd;
                            varietyObj['availableQuantity'] =rows[x]['mixedRainbowRecords'][y]['availableQuantity'];
                            varietyObj['inventory'] =rows[x]['mixedRainbowRecords'][y]['inventory'];
                            varietyObj['numberofboxes'] =rows[x]['boxes'];
                            
                            mixedRecordArray.push(varietyObj);
                        }
                        else if(rows[x]['selectedType'].includes('Rainbow'))
                        {
                            
                            var varietyObj = {}
                            varietyObj['flowerVrty'] = objRecrd;
                            varietyObj['availableQuantity'] =rows[x]['mixedRainbowRecords'][y]['availableQuantity'];
                            rainbowArray.push(varietyObj)
                        }
                        
                    }
                    if(rows[x]['selectedType'].includes('Rainbow'))
                    {
                        if(rainbowArray.length > 0)
                        {
                            rainbowObj['numberofboxes'] = rows[x]['boxes'];
                            rainbowObj['BunchNumber']=rows[x]['bunchNumber'];
                            rainbowObj['bunchVariety']=rainbowArray;
                            rainbowRecordArray.push(rainbowObj);
                        }
                    }
                }
                if(mixedRecordArray.length > 0)
                {
                    component.set("v.mixedOverView",mixedRecordArray);
                    //component.set("v.showMixedRecords",true);
                    //component.set("v.showRainbowRecords",false);
                }
                if(rainbowRecordArray.length > 0)
                {
                    component.set("v.rainbowOverView",rainbowRecordArray);
                    //component.set("v.showRainbowRecords",true);
                    //component.set("v.showMixedRecords",false);
                }
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                this.alertActionStatus('Consumables',errors,'error');
                console.error(errors);
            }
        }))
        $A.enqueueAction(action); 
    },
    updateOrderProductWithConsumables : function(component,record)
    {
        var action = component.get('c.updateOrderProductConsumables');
        
        action.setParams({"orderprods":record});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") 
            {
                component.set("v.openConsumables",false);
                var rows = response.getReturnValue();
                var farmTabselect=component.find("farmTabselection");
                farmTabselect.get("v.selectedTabId");
                var orderProdOverview=component.get("v.orderproductListOverview");
                var selectedTabOption = component.find(farmTabselect.get("v.selectedTabId"));
                if(selectedTabOption.get('v.title')=='ConfirmedUpdate')
                {
                    component.set("v.tabId","ConfirmedOrders");
                }
               // component.set("v.tabId",farmTabselect.get("v.selectedTabId"));
                //this.searchConfirmedOrderByDate(component,selectedTabOption.get('v.title'));
                
                //this.searchByDate(component);
                this.alertActionStatus('Consumables','Consumables updated successfully','success');
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                this.alertActionStatus('Consumables',errors,'error');
                console.error(errors);
            }
        }))
        $A.enqueueAction(action);   
    },
    searchConfirmedOrderByDate : function(component,status)
    {
        var currentDate=component.get('v.dateDelivery');
        var endCurrentDate = component.get('v.endDateDelivery');
        var action = component.get('c.getOrderProductPerFarm');
        var Accountname = component.get("v.accountName");
        var selectedFarm = component.get("v.selectedFarm");
        console.log('The farm is '+selectedFarm);
        
         action.setParams({"currentDate":currentDate,"enddate":endCurrentDate,"Status":status,"accountName":Accountname,"selectedFarm":selectedFarm});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") 
            {
                component.set("v.confirmedOrderList",null);
                component.set("v.confirmedOrderUpdateList",null);
                var rows = response.getReturnValue();
                console.log(rows);
                var orderwrap = [];
                var totalAllocated=0;
                var totalConfirmed =0;
                var totalAllocatedBoxes=0;
                var totalConfirmedBoxes=0;
                var totalFullyConfirmedBoxes=0;
                for(var x in rows)
                {
                    for(var t in rows[x])
                    {
                        orderwrap.push({'Opportunity':x, 'orderProdRec':rows[x][t]});
                        for(var row=0; row<rows[x][t].length; row++)
                        {
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Quantity__c'))
                            {
                                if(rows[x][t][row].orderProduct.Quantity__c!=null)
                                {
                                    totalAllocated +=rows[x][t][row].orderProduct.Quantity__c;
                                    totalAllocatedBoxes+=rows[x][t][row].orderProduct.Quantity__c/rows[x][t][row].orderProduct.Pack_rates__c;
                                    
                                } 
                            }
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Boxes__c'))
                            {
                                if(rows[x][t][row].orderProduct.Boxes__c!=null)
                                {
                                    totalFullyConfirmedBoxes +=rows[x][t][row].orderProduct.Boxes__c;
                                    
                                } 
                            }
                            
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Farm_Quantity__c'))
                            {
                                if(rows[x][t][row].orderProduct.Farm_Quantity__c!=null)
                                {
                                    totalConfirmed +=rows[x][t][row].orderProduct.Farm_Quantity__c;
                                    totalConfirmedBoxes+=rows[x][t][row].orderProduct.Farm_Quantity__c/rows[x][t][row].orderProduct.Pack_rates__c;
                                    
                                }
                            }
                            
                        }
                    }
                }
                component.set("v.confirmedOrderList",orderwrap);
                component.set("v.confirmedOrderUpdateList",orderwrap);
                component.set("v.openConfirmedSpinner",false);
                component.set("v.openPartialSpinner",false);
                component.set("v.openUpdateConfirmedSpinner",false);
                component.set("v.totalAllocated",Math.round(totalAllocated));
                component.set("v.totalConfirmed",Math.round(totalConfirmed));
                console.log('totalFullyConfirmedBoxes we here ==='+Math.round(totalFullyConfirmedBoxes));
                console.log('totalConfirmedBoxes ==='+Math.round(totalConfirmedBoxes));
                console.log('totalAllocatedBoxes ==='+Math.round(totalAllocatedBoxes));
                component.set("v.totalAllocatedBoxes",Math.round(totalAllocatedBoxes));
                component.set("v.totalFullyConfirmedBoxes",Math.round(totalFullyConfirmedBoxes));
                component.set("v.totalConfirmedBoxes",Math.round(totalConfirmedBoxes));
                
                
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    /*searchConfirmedOrderByDateProcessing : function(component,status)
    {
         var currentDate=component.get('v.dateDelivery');
        var endCurrentDate = component.get('v.endDateDelivery');
        var action = component.get('c.getOrderProductPerFarmProcessed');
        var Accountname = component.get("v.accountName");
        var selectedFarm = component.get("v.selectedFarm");
        console.log('The farm is '+selectedFarm);
        
         action.setParams({"currentDate":currentDate,"enddate":endCurrentDate,"Status":status,"accountName":Accountname,"selectedFarm":selectedFarm});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") 
            {
                component.set("v.confirmedOrderList",null);
                component.set("v.confirmedOrderUpdateList",null);
                var rows = response.getReturnValue();
                console.log(rows);
                var orderwrap = [];
                var totalAllocated=0;
                var totalConfirmed =0;
                var totalAllocatedBoxes=0;
                var totalConfirmedBoxes=0;
                var totalFullyConfirmedBoxes=0;
                for(var x in rows)
                {
                    for(var t in rows[x])
                    {
                        orderwrap.push({'Opportunity':x, 'orderProdRec':rows[x][t]});
                        for(var row=0; row<rows[x][t].length; row++)
                        {
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Quantity__c'))
                            {
                                if(rows[x][t][row].orderProduct.Quantity__c!=null)
                                {
                                    totalAllocated +=rows[x][t][row].orderProduct.Quantity__c;
                                    totalAllocatedBoxes+=rows[x][t][row].orderProduct.Quantity__c/rows[x][t][row].orderProduct.Pack_rates__c;
                                    
                                } 
                            }
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Boxes__c'))
                            {
                                if(rows[x][t][row].orderProduct.Boxes__c!=null)
                                {
                                    totalFullyConfirmedBoxes +=rows[x][t][row].orderProduct.Boxes__c;
                                    
                                } 
                            }
                            
                            if(rows[x][t][row].orderProduct.hasOwnProperty('Farm_Quantity__c'))
                            {
                                if(rows[x][t][row].orderProduct.Farm_Quantity__c!=null)
                                {
                                    totalConfirmed +=rows[x][t][row].orderProduct.Farm_Quantity__c;
                                    totalConfirmedBoxes+=rows[x][t][row].orderProduct.Farm_Quantity__c/rows[x][t][row].orderProduct.Pack_rates__c;
                                    
                                }
                            }
                            
                        }
                    }
                }
                component.set("v.confirmedOrderList",orderwrap);
                component.set("v.confirmedOrderUpdateList",orderwrap);
                component.set("v.openConfirmedSpinner",false);
                component.set("v.openPartialSpinner",false);
                component.set("v.openUpdateConfirmedSpinner",false);
                //component.set("v.totalAllocated",Math.round(totalAllocated));
                //component.set("v.totalConfirmed",Math.round(totalConfirmed));
                console.log('totalFullyConfirmedBoxes ==='+Math.round(totalFullyConfirmedBoxes));
                console.log('totalConfirmedBoxes ==='+Math.round(totalConfirmedBoxes));
                console.log('totalAllocatedBoxes ==='+Math.round(totalAllocatedBoxes));
                //component.set("v.totalAllocatedBoxes",Math.round(totalAllocatedBoxes));
                //component.set("v.totalFullyConfirmedBoxes",Math.round(totalFullyConfirmedBoxes));
                //component.set("v.totalConfirmedBoxes",Math.round(totalConfirmedBoxes));
                
                
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },*/
    fetchOrderProduct : function(component)
    {
        var OrderId = component.get("v.urlorderId");
        console.log(OrderId)
        var currentDate=new Date().toJSON().slice(0,10);
        component.set("v.dateDelivery",currentDate);
        var action = component.get('c.getOrderProductPerFarm');
        action.setParams({"currentDate":currentDate,"OrderId":OrderId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") 
            {
                component.set("v.confirmedOrderList",null);
                var rows = response.getReturnValue();
                var orderwrap = [];
                var totalAllocated=0;
                var totalConfirmed =0;
                for(var x in rows)
                {
                    orderwrap.push({'Opportunity':x, 'orderProdRec':rows[x]});
                    for(var row=0; row<rows[x].length; row++)
                    {
                        if(rows[x][row].orderProduct.Quantity__c!=null)
                        {
                            totalAllocated +=rows[x][row].orderProduct.Quantity__c;
                        }
                        
                        if(rows[x][row].orderProduct.Farm_Quantity__c!=null)
                        {
                            totalConfirmed +=rows[x][row].orderProduct.Farm_Quantity__c;
                        }
                        
                    }
                }
                component.set("v.confirmedOrderList",orderwrap);
                component.set("v.confirmedOrderUpdateList",orderwrap);
                component.set("v.totalAllocated",totalAllocated);
                component.set("v.totalConfirmed",totalConfirmed);
               
                component.set("v.orderproductList",orderwrap);
                if(rows.length==0)
                {
                    component.set("v.showRecordNoRecords",true);
                }
                else
                {
                    component.set("v.showRecordNoRecords",false);
                }
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
         }));
        $A.enqueueAction(action);
    },
    confirmGeneralOrderHelper : function(component)
    {
        var wrapper=component.get("v.inventoryWrapper")
        var orderProd=component.get("v.orderproductUpdate");
       	for(var d in orderProd)
        {
            console.log(orderProd[d]);
        }
        var inventStock=[];
        for(var x in wrapper)
        {
            
            var invntJson={};
            if(wrapper[x]['quantity']>0)
            {
                console.log(wrapper[x])
               
                for(var y in wrapper[x]['inventory'])
                {
 
                       component.set('v.inventoryRecords.'+y,wrapper[x]['inventory'][y]);
                       component.set('v.inventoryRecords.Allocated_Qty__c',wrapper[x]['quantity'])
                    
                }
               
                
            }
            
        }
       	inventStock.push(component.get('v.inventoryRecords'))
        var action = component.get('c.createOrderOppProduct');
        action.setParams({"inventories":inventStock,"orderProduct":orderProd});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
          	if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
                component.set("v.openVarieties", false);
            }
            else if (state === "ERROR") 
            {
                
            }
        }))
        $A.enqueueAction(action);
    },
    confirmedMixedRainBoxUpsert : function(component, records)
    {
        var currentDate=component.get('v.dateDelivery');
        var numberOfBoxes =  component.get('v.mixedRainbowBoxNo');
        var mixedvariety = component.get("v.mixedOverView");
        var rainbowvariety = component.get("v.rainbowOverView");
        var mixedRainbow;
        var mixedType;
        if(mixedvariety!=null)
        {
            mixedRainbow=JSON.stringify(mixedvariety);
            mixedType = "Mixed";
        }
        if(rainbowvariety != null)
        {
            mixedType = "Rainbow";
            mixedRainbow=JSON.stringify(rainbowvariety);
        }
       console.log(mixedRainbow)
        if(mixedRainbow)
        {
            var action = component.get("c.upsertMixedRainbowRecords");
            action.setParams({"orderproduct":records,"currentDate":currentDate,"numberofboxes":numberOfBoxes,"mixedRainbow":mixedRainbow,"mixedType":mixedType});
            action.setCallback(this, $A.getCallback(function (response) {
                var state = response.getState();
                if (state === "SUCCESS") 
                {
                    var rows = response.getReturnValue();
                    console.log(rows);
                    this.alertActionStatus("Mixed Variety","Mixed variety updated successfully","success");
                    component.set("v.submitmixRainbowSpinner",false);
                    component.set("v.flowerVarietyMixdRainbwConfirm",null);
                    component.set("v.flowerVarietyMixdRainbwWrap",null);
                    component.set("v.mixrainbowVariety",null);
                    component.set("v.mixedOverView",null);
                    component.set("v.rainbowOverView",null);
                    this.populateListOrderProduct(component,rows);
                }
                else if (state === "ERROR") 
                {
                    var errors = response.getError();
                    console.error(errors);
                }
            }))
            $A.enqueueAction(action);
        }
       
                                                
    },
    fetchProductSubstitute : function(component,color,length)
    {
       var deliveryDate =component.get('v.dateDelivery');
       component.set("v.flowerVarietyWrapper",null);
       var searchsubstit = component.get("v.searchsubstitute");
       var action = component.get('c.fetchFlowerVariety');
        action.setParams({"length":length,"Variety":searchsubstit,"DeliveryDate":deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.flowerVarietyWrapper",rows)
                console.log(rows);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
       /*var action = component.get('c.fetchInventory');
        action.setParams({"color":color});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.flowerVarietyWrapper",rows)
                console.log(rows);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);*/
    },
    fetchMixedRainbw: function(component)
    {
        var deliveryDate =component.get('v.dateDelivery');
        var variety = component.get("v.mixrainbowVariety");
        var action = component.get('c.fetchFlowerVariety');
        action.setParams({"Variety":variety,"DeliveryDate":deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.flowerVarietyMixdRainbwWrap",rows)
                component.set("v.mixesSpinner",false);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
                component.set("v.mixesSpinner",false);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchFlowerVarietyLKUP: function(component,varieties)
    {
        var deliveryDate =component.get('v.dateDelivery');
        var action = component.get('c.populateLookupField');
        action.setParams({"varieties":varieties,"DeliveryDate":deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.flowerVarietyMixdRainbwConfirm",rows)
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    userdetails : function(component)
    {
        var action = component.get('c.userInfo');
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.farmClassification",rows.Farm__c)
               
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchOtherFarmsOrders :function(component,orderProduct)
    {
         component.set("v.otherfarmsOrders",null)
        var currentDate=component.get('v.dateDelivery');
        var action = component.get('c.fetchOtherFarmOrders');
        component.set("v.farmOrderspinner",false)
        action.setParams({"currentDate":currentDate,"OrderId":orderProduct.Order__c ,"Variety":orderProduct.Name});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows)
                component.set("v.otherfarmsOrders",rows);
                this.fetchmixedRainbowUpdate(component)
               
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchForecastStock : function(component,forecastInvId,delivrydate)
    {
        var action = component.get('c.getforecastedStock');
        action.setParams({"forecastinventoryId":forecastInvId,'deliverydate':delivrydate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
                component.set("v.forecastStocks",rows);
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchUploadedFiles : function(component,Orderid)
    {
        var action = component.get('c.fetchUploadOrderFiles');
        action.setParams({"OrderId":Orderid});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows);
                component.set("v.orderFiles",rows);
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
    },
    populateListOrderProduct : function(component,rows)
    {
        var orderwrap = [];
        var totalAllocated=0;
        var totalConfirmed =0;
        for(var x in rows)
        {
            for(var t in rows[x])
            {
                orderwrap.push({'Opportunity':x, 'orderProdRec':rows[x][t]});
                for(var row=0; row<rows[x][t].length; row++)
                {
                    if(rows[x][t][row].orderProduct.hasOwnProperty('Quantity__c'))
                    {
                        if(rows[x][t][row].orderProduct.Quantity__c!=null)
                        {
                            totalAllocated +=rows[x][t][row].orderProduct.Quantity__c;
                        } 
                    }
                    
                    if(rows[x][t][row].orderProduct.hasOwnProperty('Farm_Quantity__c'))
                    {
                        if(rows[x][t][row].orderProduct.Farm_Quantity__c!=null)
                        {
                            totalConfirmed +=rows[x][t][row].orderProduct.Farm_Quantity__c;
                        }
                    }
                    
                }
            }
            
        }
        component.set("v.orderproductList",orderwrap);
        component.set("v.totalAllocated",totalAllocated);
        component.set("v.totalConfirmed",totalConfirmed);
    },
    show: function (cmp, event) {
        component.set("v.isLoading", true);
    },
    hide:function (cmp, event) {
        component.set("v.isLoading", false);
    },
    decodeBase64: function(s) {
        return atob(s);
    },
    downloadCSV : function(csv, filename) 
    {
        var csvFile;
        var downloadLink;
        
        // CSV file
        csvFile = new Blob([csv], {type: "text/csv"});
        
        // Download link
        downloadLink = document.createElement("a");
        
        // File name
        downloadLink.download = filename;
        
        // Create a link to the file
        //downloadLink.href = URL.createObjectURL(csvFile);
        downloadLink.href = 'data:text/csv;charset=utf-8,%EF%BB%BF' + encodeURIComponent(csv);
        // Hide download link
        downloadLink.style.display = "none";
        
        // Add the link to DOM
        document.body.appendChild(downloadLink);
        
        // Click download link
        downloadLink.click();
    },
    
})