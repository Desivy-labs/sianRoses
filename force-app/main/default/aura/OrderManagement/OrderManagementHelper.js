({
    helperMethod : function() {
        
    },
    UpdateOrder : function(component,tag)
    {
        var action = component.get('c.updateOrder');
        var orderDetails = component.get("v.customerDetails");
        action.setParams({"orderDetails":orderDetails});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Update");
                alert.set("v.severity", "info");
                component.set("v.errorMessage","Order has been updated Successfully");
                var showToast = $A.get("e.force:showToast"); 
                showToast.setParams({ 
                    'title' : 'order Details', 
                    'message' : 'Order Details updated successfully ',
                    'type': 'success'
                }); 
                showToast.fire(); 
                
                
                var rows = response.getReturnValue();
                if(rows)
                {
                    if(Object.keys(rows).length > 0)
                    {
                        if(rows.hasOwnProperty("Schedule__c"))
                        {
                            component.set("v.opportunityDetails.Schedule__c",rows.Schedule__c);
                            component.set("v.opportunityDetails.Frequency__c",rows.Frequency__c);
                            component.set("v.opportunityDetails.Frequency_Option__c",rows.Frequency_Option__c);
                            component.set("v.opportunityDetails.Lastcreateddayschedule__c",rows.Lastcreateddayschedule__c);
                            component.set("v.opportunityDetails.Schedule_End_Date__c",rows.Schedule_End_Date__c);
                            component.set("v.opportunityDetails.Schedule_Start_Date__c",rows.Schedule_Start_Date__c);
                            
                        }
                        if(rows.hasOwnProperty("OpportunityId__c"))
                        {
                            component.set("v.opportunityDetails.Id",rows.OpportunityId__c);
                        }
                        if(rows.hasOwnProperty("Type__c"))
                        {
                            component.set("v.opportunityDetails.Type_of_Order__c",rows.Type__c);
                            component.set('v.OrderType',rows.Type__c);
                        }
                        if(rows.hasOwnProperty("Total_Product_Count__c"))
                        {
                            component.set("v.opportunityDetails.Type_of_Order__c",rows.Type__c);
                            component.set('v.OrderType',rows.Type__c);
                        }
                        if(rows.hasOwnProperty("PO_Number__c"))
                        {
                            component.set("v.opportunityDetails.PO_Number__c",rows.PO_Number__c);
                        }
                        if(rows.hasOwnProperty("S_Number__c"))
                        {
                            component.set("v.opportunityDetails.S_Number__c",rows.S_Number__c);
                        }
                        
                        //component.set("v.opportunityDetails.Order_Status__c",rows.Status__c);
                        component.set("v.totalProdCount",rows.Total_Product_Count__c);
                    }
                }
                component.set("v.orderScheduleSpinner",false);
                this.getOriginalOrder(component);
                this.updateOpportunityDetails(component);
                if(tag == 'schedule')
                {
                    this.createOrderProduct(component);
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": rows.Id,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                }
                else
                {
                    component.set("v.tabId", "orderSplit"); 
                }
                var ordersplit=component.find("ordersplit");
                $A.util.removeClass(ordersplit, 'hide-order');
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Update error");
                alert.set("v.severity", "error");
                component.set("v.errorMessage",errors);
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    updateOpportunityDetails : function(component)
    {
        var opp=component.get("v.opportunityDetails");
        var action = component.get('c.updateOpportunity');
        action.setParams({"opp":opp});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
            }
            else if (state === "ERROR") {
                
            }
        }))
        $A.enqueueAction(action);
        
    },
    updateOpportunitySchedule : function(component)
    {
        var opp=component.get("v.opportunityDetails");
        //opp.NextScheduledDate__c = null;
        console.log(JSON.stringify(opp));
        var action = component.get('c.updateOpportunity');
        action.setParams({"opp":opp});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
                consoe.log(rows);
                this.createOrderProduct(component);
            }
            else if (state === "ERROR") {
                
            }
        }))
        $A.enqueueAction(action);
        
    },
    updateOrderProduct: function(component,event)
    {
        var orderId=component.get("v.order_Id");
        var orderprodWrap=component.get("v.orderproductWrapperList");
        var deliveryDate = component.get("v.customerDetails.Delivery_Date__c");
        var ordProdlist=[];
        for(var x in orderprodWrap)
        {
            ordProdlist.push(orderprodWrap[x]['OrderProd']);
        }
        var action = component.get('c.createOrderProducts');
        action.setParams({"orderProds":ordProdlist,"orderId":orderId,'DeliveryDate':deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Product Update");
                alert.set("v.severity", "info");
                component.set("v.errorMessage","Order product has been updated successfully!!");
                component.set("v.orderCreationSpinner",false);
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": orderId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
                
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Product error");
                alert.set("v.severity", "error");
                component.set("v.errorMessage",errors);
                console.error(errors);
            }
            
            
        }))
        $A.enqueueAction(action);
    },
    createOrderProduct: function(component)
    {
        var orderId=component.get("v.order_Id");
        var deliveryDate = component.get("v.customerDetails.Delivery_Date__c");
        var orderprodWrap=component.get("v.orderproductWrapperList");
        console.log(orderprodWrap);
        var ordProdlist=[];
        for(var x in orderprodWrap)
        {
            if(orderprodWrap[x]['OrderProd'].hasOwnProperty('Quantity__c'))
            {
                if(orderprodWrap[x]['OrderProd'].Quantity__c > 0)
                {
                    ordProdlist.push(orderprodWrap[x]['OrderProd']);
                }
            }
            
        }
        var action = component.get('c.createOrderProducts');
        action.setParams({"orderProds":ordProdlist,"orderId":orderId,'DeliveryDate':deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows)
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Product creation");
                alert.set("v.severity", "info");
                component.set("v.errorMessage","Order products created successfully");
                component.set("v.orderCreationSpinner",false);
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": orderId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
                
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Product creation error");
                alert.set("v.severity", "error");
                component.set("v.errorMessage",errors);
                console.error(errors);
            }
            
            
        }))
        $A.enqueueAction(action);
    },
    getOrder : function(cmp,event)
    {
        var recordId =cmp.get("v.recordId");
        var OpportunityId = cmp.get("v.OpportunityId");
        var action = cmp.get('c.getOrder');
        var accdetails=cmp.get("v.accountDetails");
        
        action.setParams({"orderId":recordId,"OpportunityId": OpportunityId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
                if(rows!=null)
                {
                    
                    
                    if(rows.hasOwnProperty('Freight_Agent__c'))
                    {
                        cmp.set("v.freightDetails.Id",rows.Freight_Agent__c);
                        cmp.set("v.freightDetails.Freight_Agent__c",rows.Freight_Agent__r.Freight_Agent__c);
                        var freightEvent = cmp.getEvent("freightAgentEvent");
                        freightEvent.setParams({"objectDetails" : cmp.get("v.freightDetails") });
                        freightEvent.fire();
                    }
                    
                    
                    cmp.set("v.accountDetails.Id",rows.Account__c);
                    cmp.set("v.accountDetails.Name",rows.Account__r.Name);
                    cmp.set("v.customerDetails", rows);
                    var acc=cmp.find("accountDetailComp");
                    //acc.set("v.existingAcc",rows);
                    
                    var lookupEvent = cmp.getEvent("lookupAccount");
                    lookupEvent.setParams({"searchString" : cmp.get("v.accountDetails") });  
                    // fire the event  
                    lookupEvent.fire();
                    
                    
                    cmp.set("v.totalProdCount",rows.Total_Product_Count__c);
                    cmp.set("v.totalGeneralProdCount",rows.Total_General_Product_Count__c);
                    
                    
                    if(recordId==null)
                    {
                        cmp.set("v.order_Id",rows.Id);
                    }
                    else
                    {
                        cmp.set("v.order_Id",rows.Id);
                    }
                    if(OpportunityId==null)
                    {
                        cmp.set("v.OpportunityId",rows.OpportunityId__c);
                    }
                    cmp.set('v.customerDetails.Type__c',rows.Type__c);
                    cmp.set('v.OrderType',rows.Type__c);
                    
                    
                    this.getFarms(cmp);
                    var compEvent = cmp.getEvent("accountEvent");
                    compEvent.setParams({"objectDetails" : cmp.get("v.accountDetails")}); 
                    compEvent.fire();
                    
                    //Schedule fetched details
                    if(rows.Schedule_End_Date__c!=null)
                    {
                        cmp.set("v.todate",rows.Schedule_End_Date__c);   
                    }
                    if(rows.Schedule_Start_Date__c!=null)
                    {
                        cmp.set("v.fromdate",rows.Schedule_Start_Date__c);
                    }
                    
                }
                
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
        
        
    },
    getOriginalOrder : function(cmp)
    {
        var frmQyty = [];
        var farmQty={};
        var frmBox = [];
        var farmBox={};
        var OpportunityId = cmp.get("v.OpportunityId");
        var action = cmp.get('c.getOriginalOrderProduct');
        action.setParams({"oppId":OpportunityId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var productlist =[];
                var prodList =[];
                var rows = response.getReturnValue();
                console.log(rows);
                cmp.set('v.originalOrderproductList', response.getReturnValue());
                var prodJson={};
                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];
                    prodJson[i]=row;
                    farmQty[row.Opportunity_Product_Id__c]=row.Quantity__c;
                    farmBox[row.Opportunity_Product_Id__c]=row.Boxes__c;
                    //productlist.push(row.Name);
                    productlist.push(row.Opportunity_Product_Id__c);
                    
                    prodList.push(row);
                }
                frmQyty.push(farmQty);
                frmBox.push(farmBox);
                cmp.set("v.quantity",frmQyty);
                cmp.set("v.farmboxes",frmBox);
                
                cmp.set("v.selectedProduct",productlist[0]);
                console.log(prodList)
                cmp.set("v.productlist",prodList);
                var total=productlist.length * 3
                cmp.set("v.totalOrderProdCount",total);
                
                this.getOriginalOrderProdPerFarm(cmp,productlist[0]);   
                // this.getSplittedOrderProd(cmp);
                
            } 
            else if (state === "ERROR") {
                var errors = response.getError();
                console.log(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    getOriginalOrderProdPerFarm : function(cmp,product)
    {
        var OpportunityId =cmp.get("v.OpportunityId");
        console.log(OpportunityId)
        var orderProdObj={};
        var genOrderProdObj={};
        var allOrderProd ={};
        var orderId=cmp.get("v.order_Id");
        var type=cmp.get('v.OrderType');
        var deliveryDate = cmp.get("v.customerDetails.Delivery_Date__c");
        var action = cmp.get('c.getOriginalOrderProdPerFarm');
        action.setParams({'prodName':product,"OpportunityId":OpportunityId,'typeOfOrder':type,'DeliveryDate':deliveryDate})
        action.setCallback(this, $A.getCallback(function (response) {
            
            var state = response.getState();
            if (state === "SUCCESS") {
                var orderProdArr=[];
                var genorderProdArr=[];
                var farms =cmp.get("v.farms");
                
                var rows = response.getReturnValue();
                console.log(rows)
                for(var x in rows)
                {
                    var orderProd = {};
                    var genOrders ={};
                    rows[x]['OrderProd']['Product_UniqueId__c']=rows[x]['OrderProd']['Opportunity_Product_Id__c']+'_'+rows[x]['OrderProd']['Farm__c'];
                    orderProd['OrderProd']=rows[x]['OrderProd'];
                    orderProd['OrderProd']['sobjectType']='Order_Product__c';
                    orderProd['OrderProd']['Order__c']=orderId;
                    orderProd['OrderProd']['Inventory__c']=rows[x]['inventoryId'];
                    orderProd['OrderProd']['Total_Stems__c']=rows[x]['totalStems'];
                    orderProd['OrderProd']['Forecast_Inventory__c']=rows[x]['forecastinventoryId'];
                    orderProd['productName']=rows[x]['productName'];
                    orderProd['prodNameFarm']=rows[x]['prodNameFarm'];
                    orderProd['availableStock']=rows[x]['availableStock'];
                    orderProd['availableForecastStock']=rows[x]['availableForecastStock'];
                    orderProd['farm']=rows[x]['farm'];
                    orderProdArr.push(orderProd);
                    
                    
                    //console.log(rows[x])
                }
                // cmp.set('v.orderproductList', null);
                console.log(orderProdArr);
                this.getOrderProduct(cmp,product,orderProdArr);   
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
        
    },
    getOrderProduct : function(cmp,prod,orderProdObject )
    {
        var prdName= prod;
        var productlist =[];
        var orderProdObj={};
        var arrayProd = [];
        var recordId =cmp.get("v.order_Id");
        var OpportunityId = cmp.get("v.OpportunityId");
        var action = cmp.get('c.getOrderProduct');
        var deliveryDate = cmp.get("v.customerDetails.Delivery_Date__c");
        action.setParams({"orderId":recordId, "productName":prod,"OpportunityId":OpportunityId,'DeliveryDate':deliveryDate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                
                console.log(orderProdObject);
                var addProduct = this.comparerObject(orderProdObject, rows);
                var arryDiff = this.diffArray(Object.keys(rows),Object.keys(orderProdObject));
                console.log(addProduct);
                
                
                if(Object.keys(rows).length === 0)
                {
                    console.log(orderProdObject)
                    cmp.set("v.orderproductWrapperList",orderProdObject);
                    cmp.set("v.orderPerFarmSpinner",false);
                    this.getOrderProductWrapper(cmp,prdName);
                    
                }
                else
                {
                    if(addProduct.length>0)
                    {
                        for(var x in addProduct)
                        {
                            rows.push(addProduct[x]); 
                        }
                    }
                    console.log(rows);
                    cmp.set("v.orderproductWrapperList",rows);
                    cmp.set("v.orderPerFarmSpinner",false);
                    this.getOrderProductWrapper(cmp,prdName);
                }
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    diffArray : function(arr1, arr2) {
        return arr1.concat(arr2).filter(function (val) {
            if (!(arr1.includes(val) && arr2.includes(val)))
                return val;
        });
    },
    comparerObject : function(object1,object2){
        
        var arrobj1=[];
        var arrobj2=[];
        var addProduct = [];
        for(var x in object1)
        {
            arrobj1.push(object1[x]['prodNameFarm']);
        }
        for(var y in object2)
        {
            arrobj2.push(object2[y]['prodNameFarm']);
        }
        console.log(this.diffArray(arrobj1,arrobj2))
        var results=this.diffArray(arrobj1,arrobj2);
        for(var x in object1)
        {
            for(var y in results)
            {
                if(object1[x]['prodNameFarm'] ==results[y])
                {
                    addProduct.push(object1[x]);
                }  
            }
            
        }
        return addProduct;
    },
    getOrderProductWrapper : function(cmp,variety)
    {
        console.log(variety)
        cmp.set('v.orderproductList',null);
        var arrayProd = [];
        var selectedOppProdId;
        var rows=cmp.get("v.orderproductWrapperList")
        for(var r in  rows)
        {
            console.log(rows[r]['OrderProd']['Opportunity_Product_Id__c']);
            
            
            ////if(rows[r]['productName']==variety)
            if(rows[r]['OrderProd']['Opportunity_Product_Id__c']==variety)
            {
                //console.log(rows[r]['OrderProd']);
                var newRowobj={};
                var row = rows[r]['OrderProd'];
                selectedOppProdId = row.Opportunity_Product_Id__c
                var oppProdId=row.Opportunity_Product_Id__c;
                var farm=row.Farm__c;
                var prod=row.Name;
                rows[r]['OrderProd']['Product_UniqueId__c']=oppProdId+'_'+farm;
                newRowobj['OrderProd']=rows[r]['OrderProd'];
                newRowobj['ForecastStock']=rows[r]['availableForecastStock']!=null ? rows[r]['availableForecastStock']:0;
                newRowobj['coldroomstock']=rows[r]['availableStock']!=null ? rows[r]['availableStock']:0;
                
                arrayProd.push(newRowobj);
            }
            
        }
        if(arrayProd.length>0 )
        {
            console.log(arrayProd)
            cmp.set('v.orderproductList', arrayProd);
        }
        var total=0;
        for(var p in arrayProd)
        {
            console .log();
            if(arrayProd[p]['OrderProd'].Quantity__c!=null)
            {
                total += arrayProd[p]['OrderProd'].Quantity__c;
            }
        }
        cmp.set("v.allocatedQuantity", total);
        cmp.set("v.orderPerFarmSpinner",false);
    },
    getSplittedOrderProd : function(cmp )
    {
        var rows=cmp.get("v.orderproductWrapperList");
        var agriflora=[];
        var equator=[];
        var maasai =[];
        var sololo =[];
        console.log(rows);
        var farmOrderProdArry = [];
        var groupedOrderPrds = this.groupBy(rows,'farm');
        for(var prd in groupedOrderPrds)
        {
            var frmorderProdObj = {};
            frmorderProdObj['Farm'] = prd;
            frmorderProdObj['OrderProducts'] = groupedOrderPrds[prd];
            farmOrderProdArry.push(frmorderProdObj);
        }
        cmp.set("v.farmProductList", farmOrderProdArry);
        for(var x in rows)
        {
            
            if(rows[x]['farm']=='Agriflora')
            {
                console.log(rows[x]['OrderProd']);
                agriflora.push(rows[x]['OrderProd']);
            }
            else if(rows[x]['farm'] == 'Equator')
            {
                equator.push(rows[x]['OrderProd']);
            }
            else if(rows[x]['farm'] == 'Maasai')
            {
                maasai.push(rows[x]['OrderProd']);
            }
            else if(rows[x]['farm'] == 'Sololo')
            {
                sololo.push(rows[x]['OrderProd']);
            }
        }
        cmp.set("v.agriFloraProductList",agriflora);
        cmp.set("v.equatorProductList",equator);
        cmp.set("v.maasaiProductList",maasai);
        cmp.set("v.sololoProductList",sololo);
        
        console.log(rows);
        var recordId =cmp.get("v.order_Id");
        var OpportunityId = cmp.get("v.OpportunityId");
        
    },
    getFarms : function(cmp)
    {
        var action = cmp.get('c.getOrderProdFarm');
        action.setCallback(this, $A.getCallback(function (response) {
            
            var state = response.getState();
            var rows = response.getReturnValue();          
            if (state === "SUCCESS") 
            {
                cmp.set("v.farms",rows);
                this.getPricebook(cmp);
            } 
            else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            } 
        }));
        $A.enqueueAction(action);
    },
    //Order schedule Action
    fetchschedule: function(component, event)
    {
        var fetchsch=component.get("c.getOpportunity");
        var oppId=component.get("v.recordId");
        fetchsch.setParams({"oppId":oppId});
        fetchsch.setCallback(this, function(response){
            var status = response.getState();
            var oppResult = response.getReturnValue();
            if (status === "SUCCESS") 
            {
                var frequency = document.getElementsByClassName('frequency');
                var daily=document.getElementsByClassName('frequency-Every');
                var specificDays=document.getElementsByClassName('specific-day');
                var weekdays=document.getElementsByClassName('weekdays');
                var monthly=document.getElementsByClassName('monthly');
                if(oppResult.Schedule_End_Date__c!=null)
                {
                    component.set("v.todate",oppResult.Schedule_End_Date__c);   
                }
                if(oppResult.Schedule_Start_Date__c!=null)
                {
                    component.set("v.fromdate",oppResult.Schedule_Start_Date__c);
                }
                
                for(var i=0; frequency[i]; ++i)
                {
                    if(oppResult.Frequency__c==frequency[i].value)
                    {
                        if(oppResult.Frequency__c == 'Daily')
                        {
                            
                            for(var x=0; daily[x]; ++x)
                            {
                                if(daily[x].value=='Every Weekday' && oppResult.Frequency_Option__c=='Every Weekday')
                                {
                                    daily[x].checked=true;
                                    component.set("v.frequency-daily",daily[x].value);
                                }
                                else if(daily[x].value=='Every day' && oppResult.Frequency_Option__c=='Every day')
                                {
                                    daily[x].checked=true;
                                    component.set("v.frequency-daily",daily[x].value);
                                }
                                    else if(daily[x].value=='Any Day' && oppResult.Frequency_Option__c=='Any Day') 
                                    {
                                        daily[x].checked=true;
                                        component.set("v.frequency-daily",daily[x].value);
                                        $(".anyday").css("display","block");
                                        for(var w=0; w<oppResult.Schedule__c.split(" ")[5].split(",").length; w++)
                                        {
                                            var wkd=oppResult.Schedule__c.split(" ")[5].split(",")[w];
                                            if(wkd!='')
                                            {
                                                for(var s=0; specificDays[s]; ++s)
                                                {
                                                    if(wkd==specificDays[s].value)
                                                    {
                                                        specificDays[s].value 
                                                        specificDays[s].checked=true 
                                                        
                                                    }                                         
                                                }
                                            }
                                        }
                                        
                                        
                                    }
                                
                            } 
                        }
                        else if(oppResult.Frequency__c == 'Weekly')
                        {
                            for(var wk=0; weekdays[wk]; ++wk)
                            {
                                if(oppResult.Schedule__c.split(" ")[5]==weekdays[wk].value)
                                {
                                    weekdays[wk].checked=true;
                                    component.set("v.frequency-weekly",weekdays[wk].value);
                                }
                                
                            }
                        }
                            else if(oppResult.Frequency__c == 'Monthly')
                            {
                                component.set("v.frequency-monthly",oppResult.Frequency_Option__c);
                                for(var mnth=0; monthly[mnth]; ++mnth)
                                {
                                    if(monthly[mnth].value==oppResult.Frequency_Option__c && monthly[mnth].value=='On day')
                                    {
                                        monthly[mnth].checked=true;
                                        component.set("v.monthlyonday",oppResult.Schedule__c.split(" ")[3]);
                                        $(".month-day").css("display","block");
                                    }
                                    else if(monthly[mnth].value==oppResult.Frequency_Option__c && monthly[mnth].value=='On Week')
                                    {
                                        monthly[mnth].checked=true;
                                        
                                        component.set("v.monthlyweekday",oppResult.Schedule__c.split(" ")[5].split("#")[0]);
                                        component.set("v.monthlyweek",oppResult.Schedule__c.split(" ")[5].split("#")[1]);
                                        $(".month-week").css("display","block");
                                    }
                                }
                                
                            }
                        
                        frequency[i].checked=true
                        component.set("v.frequency",frequency[i].value);
                        $(".frequency-"+frequency[i].value.toLowerCase()).css("display","block");
                        break;
                    }
                }
                
            }
            
        })
        $A.enqueueAction(fetchsch); 
    },
    fetchSchedule : function(cmp)
    {
        
        var rows=cmp.get("v.customerDetails");
        var frequency = document.getElementsByClassName('frequency');
        var daily=document.getElementsByClassName('frequency-Every');
        var specificDays=document.getElementsByClassName('specific-day');
        var weekdays=document.getElementsByClassName('weekdays');
        var monthly=document.getElementsByClassName('monthly');
        
        var frqcy=cmp.find("frequency")
        for(var x =0; x<frqcy.length; x++)
        {
            if(frqcy[x].get("v.text") == rows.Frequency__c)
            {
                frqcy[x].set("v.value",true);
                cmp.set("v.frequency",rows.Frequency__c);
            }
            if(frqcy[x].get("v.text") == "Daily" && frqcy[x].get("v.value"))
            {
                if(frqcy[x].get("v.value"))
                {
                    var frequencyDaily=cmp.find("frequencyDaily")
                    for(var fd=0; fd<frequencyDaily.length; fd++)
                    {
                        if(frequencyDaily[fd].get("v.text")==rows.Frequency_Option__c)
                        {
                            frequencyDaily[fd].set("v.value",true);
                            cmp.set("v.frequency_daily",rows.Frequency_Option__c);
                        } 
                        if(cmp.get("v.frequency_daily")=='Any Day')
                        {
                            var specificDays=cmp.find("specific_day")
                            for(var w=0; w<rows.Schedule__c.split(" ")[5].split(",").length; w++)
                            {
                                var wkd=rows.Schedule__c.split(" ")[5].split(",")[w];
                                if(wkd!='')
                                {
                                    for(var s=0; specificDays[s]; ++s)
                                    {
                                        if(specificDays[s].get("v.text")==wkd) 
                                        {
                                            specificDays[s].set("v.value",true)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            else if(frqcy[x].get("v.text") == "Weekly" && frqcy[x].get("v.value"))
            {
                var weekdays=cmp.find("weekdays")
                for(var wk=0; weekdays[wk]; ++wk)
                {
                    if(rows.Schedule__c.split(" ")[5]==weekdays[wk].get("v.text"))
                    {
                        weekdays[wk].set("v.value",true);
                        cmp.set("v.frequency_weekly",weekdays[wk].get("v.text"));
                    }
                    
                }
            }
                else if(frqcy[x].get("v.text") == "Monthly" && frqcy[x].get("v.value"))
                {
                    cmp.set("v.frequency_monthly",rows.Frequency_Option__c);
                    var monthly=cmp.find("monthly");
                    for(var mnth=0; monthly[mnth]; ++mnth)
                    {
                        if(monthly[mnth].get("v.text")==rows.Frequency_Option__c && monthly[mnth].get("v.text")=='On day')
                        {
                            monthly[mnth].set("v.value",true);
                            cmp.set("v.monthlyonday",rows.Schedule__c.split(" ")[3]);
                        }
                        else if(monthly[mnth].get("v.text")==rows.Frequency_Option__c && monthly[mnth].get("v.text")=='On Week')
                        {
                            monthly[mnth].set("v.value",true);
                            cmp.set("v.monthlyweekday",rows.Schedule__c.split(" ")[5].split("#")[0]);
                            cmp.set("v.monthlyweek",rows.Schedule__c.split(" ")[5].split("#")[1]);
                        }
                    }
                    
                }
            
            
            
        }
        
        
    },
    fetchCurrentStockInColdRoom :function(component,inventoryId,productId)
    {
        component.set("v.stockinlist", null);
        var action = component.get('c.getCurrentStockInColdRoom');
        action.setParams({"inventoryId":inventoryId,"productId":productId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                component.set("v.openStockSpinner",false);
                component.set("v.stockinlist",rows)
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchCurrentStockInForecast :function(component,inventoryId,deliverydate)
    {
        component.set("v.stockinlist", null);
        console.log(inventoryId);
        var action = component.get('c.getCurrentStockInForecast');
        action.setParams({"inventoryId":inventoryId,"DeliveryDate":deliverydate});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                console.log(rows)
                component.set("v.openForecastSpinner",false);
                component.set("v.stockinlist",rows)
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                console.error(errors);
            }
            
        }))
        $A.enqueueAction(action);
    },
    fetchStocksPerFarm : function(component){
        var selecedFlowerVariety = component.get("v.orderRequestProduct");
        console.log(selecedFlowerVariety);
        var deliveryDate = component.get("v.opportunityRecord.Delivery_Date__c");
        var opportunityRecord = component.get("v.opportunityRecord");
        var searchVariety = component.get("v.searchVariety");
        var searchColor = component.get("v.searchColor");
        var action = component.get('c.getStockPerFarm');
        action.setParams({"flowerVarietyId":selecedFlowerVariety, "searchVariety":searchVariety, "searchColor":searchColor, "deliveryDate":deliveryDate, "OpportunityRecord":opportunityRecord});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
                console.log(rows)
                component.set("v.orderRequests",rows);
                component.set("v.loadingSpinner", false)
                
            }
            else if (state === "ERROR") {
                component.set("v.loadingSpinner", false);
                var errors = response.getError();
                var alert=component.find("alertMessages");
                alert.set("v.title", "Order Update error");
                alert.set("v.severity", "error");
                component.set("v.errorMessage",errors);
                console.error(errors);
            }
        }));
        $A.enqueueAction(action); 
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
    convertJsontoCSV : function(component, jsonData, fileName) {
        if(!fileName){
            fileName = "sheet.csv";
        }
        
        /*  *This function converts the jsonData into CSV and then downloads it
        *the jsonData is supposed to be array of Objects with similar structure  
        *the fileName should be provided otherwise it will set the default name as below.
        */
    
        /* The code that converts the jsonData into CSV data*/
        let json = jsonData
        let fields = Object.keys(json[0])
        let replacer = function (key, value) { return value === null ? '' : value }
        let csv = json.map(function (row) {
            return fields.map(function (fieldName) {
                return JSON.stringify(row[fieldName], replacer)
            }).join(',')
        })
        console.log(csv);
        let accDetails = '"Account Name:","'+component.get("v.opportunityRecord.Account.Name")+'"';
        let oppDetails = '"Opportunity Name:","'+component.get("v.opportunityRecord.Name")+'"';
        let deliveryDate = '"Delivery Date:","'+component.get("v.opportunityRecord.Delivery_Date__c")+'",""';
        csv.unshift(fields.join(','));
        csv.unshift(deliveryDate);
        csv.unshift(oppDetails);
        csv.unshift(accDetails);
        csv = csv.join('\r\n'); 
    
        /* The code that downloads the CSD data as a .csv file*/
        let downloadLink = document.createElement("a");
        let blob = new Blob(["\ufeff", csv]);
        let url = URL.createObjectURL(blob);
        downloadLink.href = url;
        downloadLink.download = fileName;  //Name the file here
        document.body.appendChild(downloadLink);
        downloadLink.click();
        document.body.removeChild(downloadLink);
    },
    
    fetchFarmList : function(component)
    {
        var action = component.get("c.fetchPickValue");
        action.setParams({"ObjectName":"Farm_Variety__c", "field_name":"Farm_Name__c"})
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                console.log(storeResponse)
                if(storeResponse.hasOwnProperty('Farm_Name__c'))
                {
                    var options = [];
                    for(var x in storeResponse['Farm_Name__c'])
                    {
                        var obj = {};
                        obj['label'] = storeResponse['Farm_Name__c'][x].trim();
                        obj['value'] = storeResponse['Farm_Name__c'][x].trim();
                        options.push(obj);
                    }
                    console.log(options);
                    component.set('v.farmlist', options);
                }
                
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                if (errors) 
                {
                    if (errors[0] && errors[0].message) 
                    {
                        console.log("Error message: " + errors[0].message);
                        this.alertActionStatus('Error',errors[0].message,'error');
                        //component.set("v.error", errors[0].message);
                    }
                } 
                
            }
        });
        $A.enqueueAction(action);
    },
    getPricebook : function(component)
    {
        var productRecords = component.get("v.productRecord");
        var OrderId=component.get("v.order_Id");
        var OpportunityId = component.get("v.OpportunityId");
        var opportunityRecord = component.get("v.opportunityRecord");
        var action = component.get('c.fetchPricebooks');
        action.setParams({'opportunityid':OpportunityId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var results = response.getReturnValue();
                var pricebooks = [];
                for(var x in results)
                {
                    var obj = {};
                    obj['label']= results[x]['Name'];
                    obj['value']= results[x]['Id'];
                    pricebooks.push(obj);
                }
                component.set("v.loadingSpinner",false);
                component.set("v.priceBooklist",pricebooks);
                component.set("v.showMessage",false);
                
                
            }
            else if (state === "ERROR") 
            {
                component.set("v.loadingSpinner",false)
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
        }));
        $A.enqueueAction(action);
    },
    getExistingProducts : function(component,event)
    {
        this.getOrder(component,event);
        var productRecords = component.get("v.productRecord");
        var OrderId=component.get("v.order_Id");
        var OpportunityId = component.get("v.OpportunityId");
        var opportunityRecord = component.get("v.opportunityRecord");
        var action = component.get('c.fetchOpportunityProdOrderProd');
        action.setParams({"opportunityId":OpportunityId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var results = response.getReturnValue();
                console.log(results)
                var records = [];
                for(var x in results)
                {
                    if(results[x].hasOwnProperty('orderProds'))
                    {
                        for(var o in results[x]['orderProds'])
                            records.push(results[x]['orderProds'][o]);
                    }
                }
                console.log(records) 
                if(results.length > 0 )
                {
                    let orderRequestRecords = component.get("v.orderRequestRecords");
                    if(orderRequestRecords.length > 0){
                        component.set("v.productRecord",records.concat(orderRequestRecords));
                        component.set("v.orderRequestRecords", []);
                    } else {
                        component.set("v.productRecord",records);
                    }
                    var farmArray = [];
                    for(var p in records)
                    {
                        farmArray.push(records[p].FarmName);
                    }
                    var uniqueArray = Array.from(new Set(farmArray));
                    console.log(uniqueArray)
                    component.set("v.farmOptionList",uniqueArray);
                    component.set("v.existingProductRecord",results);
                }
                component.set("v.showMessage",false);
                
            }
            else if (state === "ERROR") 
            {
                component.set("v.loadingSpinner",false)
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
        }));
        $A.enqueueAction(action);
    },
    getlookupDetails: function(component,event,records)
    {
        var action = component.get('c.populateLookupDetails');
        action.setParams({"products":records});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var results = response.getReturnValue();
                component.set("v.loadingSpinner",false);
                console.log(results)  
                if(component.get("v.isOrderRequest")){
                    component.set("v.orderRequestRecords",results);
                }
                component.set("v.productRecord",results); 
                component.set("v.showMessage",false);
                
            }
            else if (state === "ERROR") 
            {
                component.set("v.loadingSpinner",false)
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                // Display the message
                console.error(message);
                component.set("v.showMessage",true);
                component.set("v.MessageTitle",'Error');
                component.set("v.messageTheme","slds-theme_error");
                component.set("v.errorMessage",message)
                component.set("v.isErrorAlert",true);
                this.alertActionStatus("Error",message,"error");
            }
        }));
        $A.enqueueAction(action);
    },
    
    createOppProdOrdrProd : function(component)
    {
        var productRecords = component.get("v.productRecord");
        var validate = ["totalstems","salesprice"];
        var error = this.validateInput(component,validate);
        for(var x in productRecords)
        {
            if(!productRecords[x]['ProductId'])
            {
                error.push(false);
            }
        }
        if(error.includes(false))
        {
            this.alertActionStatus("Error!","Complete all the fields","error");
            component.set("v.loadingSpinner",false);
            component.set("v.showMessage",true);
            component.set("v.MessageTitle",'Error');
            component.set("v.messageTheme","slds-theme_error");
            component.set("v.errorMessage",'Complete all the fields')
            component.set("v.isErrorAlert",true);
        }
        else
        {
            var OrderId=component.get("v.order_Id");
            var OpportunityId = component.get("v.OpportunityId");
            var opportunityRecord = component.get("v.opportunityRecord");
            var existingProd = component.get("v.existingProductRecord");
            var action = component.get('c.createOpportunityProduct');
            action.setParams({'orderDetails':JSON.stringify(productRecords),"oppProdDetails":JSON.stringify(existingProd),"orderId":OrderId,"opportunityId":OpportunityId,"OpportunityRecord":opportunityRecord});
            action.setCallback(this, $A.getCallback(function (response) {
                var state = response.getState();
                if (state === "SUCCESS") 
                {
                    var results = response.getReturnValue();
                    var farmArray = [];
                    for(var x in productRecords)
                    {
                        farmArray.push(productRecords[x].FarmName);
                    }
                    var uniqueArray = Array.from(new Set(farmArray));
                    console.log(uniqueArray)
                    component.set("v.farmOptionList",uniqueArray);
                    //component.set("v.loadingSpinner",false);
                    component.set("v.showMessage",false);
                    this.alertActionStatus("Success!","Record submit successfully","success");
                    this.getExistingProducts(component);
                    
                }
                else if (state === "ERROR") 
                {
                    component.set("v.loadingSpinner",false)
                    let errors = response.getError();
                    let message = 'Unknown error'; // Default error message
                    // Retrieve the error message sent by the server
                    if (errors && Array.isArray(errors) && errors.length > 0) {
                        for (var i = 0; i < errors.length; i++) { 
                            message = message +'Error'+ i + ':' + errors[i].message;
                        }
                    }
                    // Display the message
                    console.error(message);
                    component.set("v.showMessage",true);
                    component.set("v.MessageTitle",'Error');
                    component.set("v.messageTheme","slds-theme_error");
                    component.set("v.errorMessage",message)
                    component.set("v.isErrorAlert",true);
                    this.alertActionStatus("Error",message,"error");
                }
            }));
            $A.enqueueAction(action);
        }
    },
    validateInput : function(component,validate)
    {
        var errorStatus = [];
        for(var x in validate)
        {
            var validateComp = component.find(validate[x]);
            if(validateComp)
            {
                if(Array.isArray(validateComp))
                {
                    var allValid = validateComp.reduce(function (validSoFar, inputCmp) {
                        inputCmp.reportValidity();
                        return validSoFar && inputCmp.checkValidity();
                    }, true);
                    errorStatus.push(allValid);
                }
                else
                {
                    validateComp.reportValidity();
                    validateComp.checkValidity()
                    errorStatus.push(validateComp.checkValidity()); 
                }
            }
        }
        return errorStatus;
    },
    uniqueId : function() 
    {
        var text = "";
        var possible = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        
        for (var i = 0; i < 10; i++)
            text += possible.charAt(Math.floor(Math.random() * possible.length));
        
        return text;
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
    groupBy : function(objectArray, property) 
    {
            return objectArray.reduce((ordProd, obj) => {
                const key =obj[property];
                if (!ordProd[key]) {
                ordProd[key] = [];
            }
                                      // Add object to list for given key's value
                                      ordProd[key].push(obj);
            return ordProd;
        }, {});
    },
    show: function (cmp, event) {
        component.set("v.isLoading", true);
    },
    hide:function (cmp, event) {
        component.set("v.isLoading", false);
    },
    decodeBase64: function(s) {
        return atob(s);
    }
})