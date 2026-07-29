({
	
	doinit : function(component, event, helper) {
		console.log('Aura Component Loaded');
		//helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
         helper.getConfirmedBoxesPerFarm(component);
	},
    
    fetchOrderProducts : function(component, event, helper) {
        console.log(component.get("v.pageReference").state.Id);
        component.set("v.urlorderId",component.get("v.pageReference").state.Id);
        helper.fetchOrderProduct(component);
        //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
        helper.userdetails(component);
        //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
         helper.getConfirmedBoxesPerFarm(component);
        component.set("v.farmOrderspinner",false)
	},
    changeTabType : function(component, event, helper) {
        
        var type = event.getSource().get("v.title");
        var selectedFarm = component.get("v.selectedFarm");
        window.selectTabTitle=type;
        if(type == "Awaiting")
        {
            helper.getFulfilledBoxesPerFarm(component);
            helper.searchConfirmedOrderByDate(component,'Confirmed');
            component.set("v.orderproductList",null);
            component.set("v.openAwaitingSpinner",true)
            component.set("v.moveTotabOption",type)
              helper.searchConfirmedOrderByDate(component,'Confirmed');
           //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
			helper.searchByDate(component);
        }
        
        else if(type == "Confirmed")
        {
           helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openConfirmedSpinner",true);
		   component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderList",null);
           component.set("v.confirmedOrderUpdateList",null);
           helper.searchConfirmedOrderByDate(component,'Confirmed');
           //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
           component.set("v.moveTotabOption",type)
        }
        else if(type == 'partially')
        {
            helper.getFulfilledBoxesPerFarm(component);
            component.set("v.openPartialSpinner",true);
            component.set("v.confirmedOrderList",null);
            component.set("v.confirmedOrderUpdateList",null);   
             helper.searchConfirmedOrderByDate(component,'Partial');
             //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
            component.set("v.moveTotabOption",type);
        }
        else if(type == 'ConfirmedUpdate')
        {
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderUpdateList",null);
              helper.searchConfirmedOrderByDate(component,'Confirmed');
             //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
           helper.searchConfirmedOrderByDate(component,'Confirmed');
           component.set("v.moveTotabOption",type);
        }
       else if(type == 'ConfirmedFully')
        {
            console.log(type+' Has been Selected');
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openConfirmedSpinner",true);
		   component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderList",null);
           component.set("v.confirmedOrderUpdateList",null);
          helper.searchConfirmedOrderByDate(component,'Confirmed');            
            //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
           component.set("v.moveTotabOption",type)
        }
         else if(type =='partiallyFully')
        {
              console.log(type+' Has been Selected');
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openConfirmedSpinner",true);
		   component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderList",null);
           component.set("v.confirmedOrderUpdateList",null);
            helper.searchConfirmedOrderByDate(component,'Partial');            
           //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
           helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
           component.set("v.moveTotabOption",type)
        }
    },
    unhideSelectedVariety : function(component, event, helper)
    {
        var selectvarty = component.find("selectVariety");
         $A.util.addClass(selectvarty, 'slds-show');
         $A.util.removeClass(selectvarty, 'slds-hide');
    },
    
    search : function(component, event, helper)
    {
        component.set("v.urlorderId",null);
        //helper.searchByDate(component);

        if(selectTabTitle == "Awaiting")
        {
            helper.getFulfilledBoxesPerFarm(component);
            component.set("v.orderproductList",null);
            component.set("v.openAwaitingSpinner",true)
			helper.searchByDate(component);
            helper.searchConfirmedOrderByDate(component,'Confirmed');
            //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
            helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
        }
        else if(selectTabTitle == "Confirmed")
        {
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openConfirmedSpinner",true);
           component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderList",null);
           component.set("v.confirmedOrderUpdateList",null);
           helper.searchConfirmedOrderByDate(component,'Confirmed');
             //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
        }
        else if(selectTabTitle == 'partially')
        {
            helper.getFulfilledBoxesPerFarm(component);
            component.set("v.openPartialSpinner",true);
            component.set("v.confirmedOrderList",null);
            component.set("v.confirmedOrderUpdateList",null);
            helper.searchConfirmedOrderByDate(component,'Partial');
             
        }
        else if(selectTabTitle == "ConfirmedFully")
        {
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openConfirmedSpinner",true);
           component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderList",null);
           component.set("v.confirmedOrderUpdateList",null);
           helper.searchConfirmedOrderByDate(component,'Confirmed');
          //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
        }
        else if(selectTabTitle == 'partiallyFully')
        {
            helper.getFulfilledBoxesPerFarm(component);            
            component.set("v.openPartialSpinner",true);
            component.set("v.confirmedOrderList",null);
            component.set("v.confirmedOrderUpdateList",null);
            //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
        
            helper.searchConfirmedOrderByDate(component,'Partial');
        }
        else if(selectTabTitle == 'ConfirmedUpdate')
        {
            helper.getFulfilledBoxesPerFarm(component);
           component.set("v.openUpdateConfirmedSpinner",true);
           component.set("v.confirmedOrderUpdateList",null);
           helper.searchConfirmedOrderByDate(component,'Confirmed');
         //helper.searchConfirmedOrderByDateProcessing(component,'Confirmed');
         helper.getFulfilledBoxesPerFarm(component);
             helper.getConfirmedBoxesPerFarm(component);
        }
    },
    
    outputDateOnTitle : function(component, event, helper)
    {
        component.set('v.dateDeliveryAlert',component.get("v.dateDelivery"))
    },
    
   
    OrderManagement : function(component, event, helper)
    {
        //Order Comment
        component.set("v.orderProdComment", null)
        
        var record=event.getSource().get("v.name");

        //Rainbow and mixed orders
        if(record.orderProduct.Name=='Mixed' || record.orderProduct.Name=='Rainbow' || record.orderProduct.isMixed__c || record.orderProduct.isRainbow__c)
        {
            component.set("v.showhidemixedrainbw","block")
        }
        else
        {
            component.set("v.showhidemixedrainbw","none")
        }
        if(record.orderProduct.Name=='Rainbow' || record.orderProduct.isRainbow__c )
        {
            component.set("v.showRainbowBunches","block");
            component.set("v.showRainbowRecords",true);
            component.set("v.showmixedboexno","none")
        }
        else
        {
            component.set("v.showRainbowBunches","none");
        }
        if(record.orderProduct.Name=='Mixed' || record.orderProduct.isMixed__c )  
        {
            component.set("v.showMixedRecords",true);
            component.set("v.showmixedboexno","block")
        }
        else
        {
            component.set("v.showmixedboexno","none")
        }
       

       //Clear mixed/Rainbow search
        component.set("v.flowerVarietyMixdRainbwWrap",null);
        component.set("v.flowerVarietyMixdRainbwConfirm",null);
        component.set("v.rainbowOverView",null);
        component.set("v.mixedOverView",null);
        component.set("v.mixedRainbwTab","variety");
        
        
       
        
        component.set("v.orderproductUpdate",record.orderProduct);
        console.log(JSON.stringify(record.orderProduct));
        var gf = JSON.stringify(record.orderProduct);
        window.localStorage.setItem("selectOrderProd",gf);
        component.set("v.orderproductRecord",record.orderProduct);
        component.set("v.orderProdComment", null)
        
        component.set("v.orderProdSpecification",record.orderProduct.Order__r.Special_Instruction__c);
        component.set("v.reminderDate",record.orderProduct.Reminder_Date__c);
        
        component.set("v.requestedStems",record.orderProduct.Quantity__c);
        //Other Orders
        helper.fetchOtherFarmsOrders(component,record.orderProduct);
        //Forecast Stock
        helper.fetchForecastStock(component,record.orderProduct.Forecast_Inventory__c, record.orderProduct.Order__r.Delivery_Date__c);
        
        //Uploaded Specifications
        helper.fetchUploadedFiles(component,record.orderProduct.Order__c)
        
        component.set("v.openOrderManagement",true);
    },
    changeOrderVariety : function(component, event, helper)
    {
        var fvRcd=event.getSource().get("v.name");
        var fv = fvRcd.flowerVrty;
        console.log(JSON.stringify(fv));
        var record=component.get("v.orderproductRecord");
        var orderprod =[];
        record.Name= fv.Name;
        record.Productid__c =fv.Product__c;
        orderprod.push(JSON.parse(window.localStorage.getItem("selectOrderProd")).Id);
        console.log(orderprod)
        //var prodList = component.get("v.orderproductList");
       
       //component.set("v.orderproductList",prodList);
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : 'Variety Change', 
            'message' : 'Variety has been changed to  '+record.Name,
            'type': 'success'
        }); 
        showToast.fire(); 
        component.set("v.openVarieties", false);
        
        var orderProdWrap =  orderProdWrap=component.get("v.orderproductList");
       
       
        var orderProdWrapArry =[];
        for(var x in orderProdWrap )
        {
            var neworderProdWrap = {};
            var overviewArray = [];
            
            for(var y in orderProdWrap[x].orderProdRec)
            {
                if(orderprod.indexOf(orderProdWrap[x].orderProdRec[y].orderProduct.Id)>-1)
                {
                    neworderProdWrap['Opportunity']=orderProdWrap[x].Opportunity;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Name=fv.Name;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Productid__c =fv.Product__c;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Product__c =fv.Product__c;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Flower_Variety__c =fv.Id;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Inventory__c = fvRcd.inventory;
                    orderProdWrap[x].orderProdRec[y].orderProduct.isSubstitute__c = true;
                    overviewArray.push(orderProdWrap[x].orderProdRec[y]);
                    console.log(overviewArray)
                }
                else
                {
                    neworderProdWrap['Opportunity']=orderProdWrap[x].Opportunity;
                    overviewArray.push(orderProdWrap[x].orderProdRec[y]);
                     console.log(overviewArray)
                }
            }
            if(neworderProdWrap.Opportunity!=null)
            {
                neworderProdWrap['orderProdRec']=overviewArray;
                orderProdWrapArry.push(neworderProdWrap);
            }
        }
	    component.set("v.orderproductList",orderProdWrapArry);
       
        
        //console.log(record)
    },
    changeConfirmedVariety:function(component, event, helper)
    {
        var fvRcd=event.getSource().get("v.name");
        var fv = fvRcd.flowerVrty;
        console.log(JSON.stringify(fv));
        var record=component.get("v.orderproductRecord");
        var orderprod =[];
        record.Name= fv.Name;
        record.Productid__c =fv.Product__c;
        orderprod.push(JSON.parse(window.localStorage.getItem("selectOrderProd")).Id);
        console.log(orderprod)
        //var prodList = component.get("v.orderproductList");
       
       //component.set("v.orderproductList",prodList);
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : 'Variety Change', 
            'message' : 'Variety has been changed to  '+record.Name,
            'type': 'success'
        }); 
        showToast.fire(); 
        component.set("v.openVarieties", false);
        
        var orderProdWrap =  orderProdWrap=component.get("v.confirmedOrderList");
       
       
        var orderProdWrapArry =[];
        for(var x in orderProdWrap )
        {
            var neworderProdWrap = {};
            var overviewArray = [];
            
            for(var y in orderProdWrap[x].orderProdRec)
            {
                if(orderprod.indexOf(orderProdWrap[x].orderProdRec[y].orderProduct.Id)>-1)
                {
                    neworderProdWrap['Opportunity']=orderProdWrap[x].Opportunity;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Name=fv.Name;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Productid__c =fv.Product__c;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Product__c =fv.Product__c;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Flower_Variety__c =fv.Id;
                    orderProdWrap[x].orderProdRec[y].orderProduct.Inventory__c = fvRcd.inventory;
                    orderProdWrap[x].orderProdRec[y].orderProduct.isSubstitute__c = true;
                    overviewArray.push(orderProdWrap[x].orderProdRec[y]);
                    console.log(overviewArray)
                }
                else
                {
                    neworderProdWrap['Opportunity']=orderProdWrap[x].Opportunity;
                    overviewArray.push(orderProdWrap[x].orderProdRec[y]);
                     console.log(overviewArray)
                }
            }
            if(neworderProdWrap.Opportunity!=null)
            {
                neworderProdWrap['orderProdRec']=overviewArray;
                orderProdWrapArry.push(neworderProdWrap);
            }
        }
	    component.set("v.confirmedOrderList",orderProdWrapArry);
    },
    searchsubstituteController:function(component, event, helper)
    {
        var record = component.get("v.orderproductRecord");
        console.log(record)
        //Substitute orders   
     	if(record.hasOwnProperty('Inventory__r'))
        {
            helper.fetchProductSubstitute(component,record.Name,record.Inventory__r.Flower_Variety__r.Flower_Length__c);
        }
        
    },
    searchMixRainProds: function(component, event, helper)
    {
        component.set("v.mixesSpinner",true);
        helper.fetchMixedRainbw(component);
    },
    consumableManagement: function(component, event, helper)
    {
        var orderprdRecd=event.getSource().get("v.name");
        console.log(orderprdRecd['orderProduct']); 
        for(var x in orderprdRecd)
        {
            console.log(x+' '+orderprdRecd[x]);
        }
        component.set("v.orderproductConsumableRecord",orderprdRecd['orderProduct']);
        component.set("v.orderproductConsumable.Order__c",orderprdRecd['orderProduct'].Order__c);
        component.set("v.orderproductConsumable.Id",orderprdRecd['orderProduct'].Id);
        component.set("v.orderproductConsumable.Sleeve_Type__c",orderprdRecd['orderProduct'].Sleeve_Type__c);
        component.set("v.orderproductConsumable.Sleeve_Quantity__c",orderprdRecd['orderProduct'].Sleeve_Quantity__c);
        //if(orderprdRecd['orderProduct'].hasOwnProperty('Sleeve_Type__r'))
        //{
            component.set("v.sleeveStockAtHand",orderprdRecd.sleeveStock );
        //}
        component.set("v.orderproductConsumable.Flower_Food__c",orderprdRecd['orderProduct'].Flower_Food__c);
        component.set("v.orderproductConsumable.Flower_Food_Quantity__c",orderprdRecd['orderProduct'].Flower_Food_Quantity__c);
        //if(orderprdRecd.orderProduct.hasOwnProperty('Flower_Food__r'))
        //{
           component.set("v.flowerfoodStockAtHand",orderprdRecd.flowerStock );
        //}
        component.set("v.orderproductConsumable.Box_Type__c",orderprdRecd['orderProduct'].Box_Type__c);
        component.set("v.boxStockAtHand",orderprdRecd.boxStock);
        component.set("v.orderproductConsumable.Tags__c",orderprdRecd['orderProduct'].Tags__c);
        component.set("v.orderproductConsumable.Tags_Quantity__c",orderprdRecd['orderProduct'].Tags_Quantity__c);
        if(orderprdRecd['orderProduct'].hasOwnProperty('Tags__r'))
        {
           component.set("v.orderproductConsumable.Tags__r.Consumable_Stock_At_Hand__c",orderprdRecd['orderProduct'].Tags__r.Consumable_Stock_At_Hand__c);
        }
        console.log(JSON.stringify(component.get("v.orderproductConsumable")));
        component.set("v.openConsumables",true);
    },
    overViewmixedRainbow : function(component, event, helper)
    {
        
        var numberofbunch=component.get("v.rainbowBunchesNo");
        var numberOfBoxes =  component.get('v.mixedRainbowBoxNo');
        var confirmed = component.get("v.mixrainbowVarietyRemainQty");
        var variety=component.get("v.flowerVarietyMixdRainbwConfirm");
        var mixedRainbwOption = component.get("v.orderproductRecord");
        var mixedRecords1 = [];
        var mixedRecords2 = [];
        var combineRecords = [];
        var insertRecords = [];
        var combbuncherPerVariety = {};
        var errorArray = [];
        for(var x in variety)
        {
            if(variety[x].hasOwnProperty("flowerVrty"))
            {
                if(variety[x]['flowerVrty'].hasOwnProperty("Id"))
                {
                	insertRecords.push(variety[x]);
                }
                else
                {
                    errorArray.push(false)
                }
            }
        }
        if(errorArray.includes(false))
        {
            helper.alertActionStatus("Error","Make sure you have captured all varieties","error")
        }
        else
        {
            if(mixedRainbwOption.Name=='Rainbow' || mixedRainbwOption.isRainbow__c)
            {
                var allorders=component.get("v.rainbowOverView");
                if(allorders!=null)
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
                        mixedRecords2.push(varietyRecords);
                    } 
                }
                if(variety!=null)
                {
                    var buncherPerVariety = {};
                    buncherPerVariety['numberofboxes']=numberOfBoxes;
                    buncherPerVariety['BunchNumber']=numberofbunch;
                    buncherPerVariety['bunchVariety']=insertRecords;
                    mixedRecords2.push(buncherPerVariety);
                }
                var bunchNo = component.find("bunchNumberId");
                var boxNumber = component.find("boxNumberRainbow");
                if(boxNumber.get("v.value")==null)
                {
                    boxNumber.set("v.errors", [{message:"Number of boxes is blank"}]);
                }
                if(bunchNo.get("v.value")==null)
                {
                    bunchNo.set("v.errors", [{message:"Number of bunch is blank"}]);
                }
                if(bunchNo.get("v.value")!=null && boxNumber.get("v.value")!=null)
                {
                    bunchNo.set("v.errors", null);
                    bunchNo.set("v.value",null)
                    component.set("v.mixedRainbwTab","varietyOverView");
                    component.set("v.rainbowOverView",mixedRecords2);
                    component.set("v.flowerVarietyMixdRainbwConfirm",null);
                }
                
            }
            else if(mixedRainbwOption.Name=='Mixed' || mixedRainbwOption.isMixed__c )
            {
                component.set("v.mixedOverView",insertRecords); 
                component.set("v.mixedRainbwTab","varietyOverView");
                component.set("v.flowerVarietyMixdRainbwConfirm",null);
            }
        }
        //helper.rainbowOrder(component,mixedRecords1);
      
        
        //component.set("v.rainbowOverView",mixedRecords2);
        
    },
    EditOverViewmixedRainbow : function(component, event, helper)
    {
        
        var numberofbunch=component.get("v.rainbowBunchesNo");
        var numberOfBoxes =  component.get('v.mixedRainbowBoxNo');
        var confirmed = component.get("v.mixrainbowVarietyRemainQty");
        var variety=component.get("v.flowerVarietyMixdRainbwConfirm");
        var mixedRainbwOption = component.get("v.orderproductRecord");
        var mixedRecords1 = [];
        var mixedRecords2 = [];
        var combineRecords = [];
        var insertRecords = [];
        var combbuncherPerVariety = {};
              
        var errorArray = [];
        for(var x in variety)
        {
            if(variety[x].hasOwnProperty("flowerVrty"))
            {
                if(variety[x]['flowerVrty'].hasOwnProperty("Id"))
                {
                	insertRecords.push(variety[x]);
                }
                else
                {
                    errorArray.push(false)
                }
            }
        }
        if(errorArray.includes(false))
        {
            helper.alertActionStatus("Error","Make sure you have captured all varieties","error")
        }
        else
        {
            if(mixedRainbwOption.Name=='Rainbow' || mixedRainbwOption.isRainbow__c)
            {
                var index = component.get("v.editMixedRainbowIndex")
                var allorders=component.get("v.rainbowOverView");
                if(allorders!=null)
                {
                    for(var m in allorders)
                    {
                        if(index == m)
                        {
                            if(allorders[m].hasOwnProperty("numberofboxes"))
                            {
                                allorders[m]['numberofboxes'] = numberOfBoxes;
                            }
                            if(allorders[m].hasOwnProperty("BunchNumber"))
                            {
                                allorders[m]['BunchNumber'] = numberofbunch;
                            }
                            console.log(m+' '+JSON.stringify(allorders[m]))
                            var varietyRecords = {};
                            var recrds = JSON.parse(JSON.stringify(allorders[m]));
                            for(var v in recrds)
                            {
                                varietyRecords[v]=allorders[m][v];
                            }
                            mixedRecords2.push(varietyRecords);
                        }
                    } 
                }
                /*if(variety!=null)
            {
                var buncherPerVariety = {};
                buncherPerVariety['numberofboxes']=numberOfBoxes;
                buncherPerVariety['BunchNumber']=numberofbunch;
                buncherPerVariety['bunchVariety']=insertRecords;
                mixedRecords2.push(buncherPerVariety);
            }*/
            var bunchNo = component.find("bunchNumberId");
            var boxNumber = component.find("boxNumberRainbow");
            if(boxNumber.get("v.value")==null)
            {
                boxNumber.set("v.errors", [{message:"Number of boxes is blank"}]);
            }
            if(bunchNo.get("v.value")==null)
            {
                bunchNo.set("v.errors", [{message:"Number of bunch is blank"}]);
            }
            if(bunchNo.get("v.value")!=null && boxNumber.get("v.value")!=null)
            {
                bunchNo.set("v.errors", null);
                bunchNo.set("v.value",null)
                component.set("v.mixedRainbwTab","varietyOverView");
                component.set("v.rainbowOverView",mixedRecords2);
                component.set("v.flowerVarietyMixdRainbwConfirm",null);
            }
            
        }
            else if(mixedRainbwOption.Name=='Mixed' || mixedRainbwOption.isMixed__c )
            {
                component.set("v.mixedOverView",insertRecords); 
                component.set("v.mixedRainbwTab","varietyOverView");
                component.set("v.flowerVarietyMixdRainbwConfirm",null);
            }
            
            //helper.rainbowOrder(component,mixedRecords1);
            
            
            //component.set("v.rainbowOverView",mixedRecords2);
        }
        
    },
    confirmmixedRainbow : function(component, event, helper)
    {
       
        var confirmed = component.get("v.mixrainbowVarietyRemainQty");
        var variety=component.get("v.flowerVarietyMixdRainbwConfirm");
        var mixedRainbwOption = component.get("v.orderproductRecord");
        var insertRecords = [];
        var upsertRecords = [];
      
        
        
        for(var x in variety)
        {
            console.log(x+' '+variety[x].flowerVrty);
            insertRecords.push(variety[x]);
        }
      
        for(var d in insertRecords)
        {
            var insertObj={};
            console.log(d+' '+insertRecords[d].flowerVrty['Name'])
            if(d == 0)
            {
                
                insertObj['sobjectType'] = 'Order_Product__c';
                insertObj['Name']=insertRecords[d].flowerVrty['Name'];
                insertObj['Id']=mixedRainbwOption.Id;
                insertObj['Flower_Variety__c'] = insertRecords[d].flowerVrty['Id'];
                insertObj['Farm_Quantity__c'] = insertRecords[d].flowerVrty['Farm_Quantity__c'];
                insertObj['Quantity__c'] = insertRecords[d].flowerVrty['Farm_Quantity__c'];
                insertObj['Forecast_Inventory__c'] = insertRecords[d].inventory;
                insertObj['Farm__c'] = mixedRainbwOption.Farm__c;
                //insertObj['Length__c'] = mixedRainbwOption.Length__c;
                insertObj['Headsize__c'] = mixedRainbwOption.Headsize__c;
                insertObj['Order__c'] = mixedRainbwOption.Order__c;
                insertObj['Opportunity__c'] = mixedRainbwOption.Opportunity__c;
                insertObj['Opportunity__c'] = mixedRainbwOption.Opportunity__c;
                insertObj['Status__c'] = mixedRainbwOption.Status__c;
                insertObj['Bunching__c'] = 10;
                insertObj['Product_UniqueId__c']= insertRecords[d].flowerVrty['Id']+'_'+mixedRainbwOption.Farm__c;
                insertObj['isMixedRainbow__c'] = true;
                	
            }
            else
            {
                insertObj['sobjectType'] = 'Order_Product__c';
                insertObj['Name']=insertRecords[d].flowerVrty['Name'];
                insertObj['Flower_Variety__c'] = insertRecords[d].flowerVrty['Id'];
                insertObj['Farm_Quantity__c'] = insertRecords[d].flowerVrty['Farm_Quantity__c'];
                insertObj['Quantity__c'] = insertRecords[d].flowerVrty['Farm_Quantity__c'];
                insertObj['Forecast_Inventory__c'] = insertRecords[d].inventory;
                insertObj['Farm__c'] = mixedRainbwOption.Farm__c;
                //insertObj['Length__c'] = mixedRainbwOption.Length__c;
                insertObj['Headsize__c'] = mixedRainbwOption.Headsize__c;
                insertObj['Order__c'] = mixedRainbwOption.Order__c;
                insertObj['Status__c'] = mixedRainbwOption.Status__c;
                insertObj['Bunching__c'] = 10;
                insertObj['Opportunity__c'] = mixedRainbwOption.Opportunity__c;
                insertObj['Product_UniqueId__c']= insertRecords[d].flowerVrty['Id']+'_'+mixedRainbwOption.Farm__c;
                insertObj['isMixedRainbow__c'] = true;
                
            }
            upsertRecords.push(insertObj);
           
        }
        component.set("v.flowerVarietyMixdRainbwConfirm",null)
        
        //helper.confirmedMixedRainBoxUpsert(component,upsertRecords,mixedRainbwOption.Order__c,mixedRainbwOption.Quantity__c)
        if(mixedRainbwOption.Name=='Mixed' ||  mixedRainbwOption.isMixed__c )
        {
           
            var boxNumber = component.find("boxNumber");
            if(boxNumber.get("v.value")==null)
            {
                boxNumber.set("v.errors", [{message:"Number of boxes is blank"}]);
            }
            else
            {
                var mixed = component.get("v.mixedOverView");
                var numberOfBoxes =  component.get('v.mixedRainbowBoxNo');
                for(var x in mixed)
                {
                    mixed[x]['numberofboxes'] = numberOfBoxes;
                    
                }
                component.set("v.mixedOverView",mixed);
                boxNumber.set("v.errors", null);
                component.set("v.submitmixRainbowSpinner",true);
                helper.confirmedMixedRainBoxUpsert(component,mixedRainbwOption);
            }
        }
        else
        {
            component.set("v.submitmixRainbowSpinner",true);
            helper.confirmedMixedRainBoxUpsert(component,mixedRainbwOption);
        }
        
        console.log(upsertRecords)
       
    },
    editMixedRainbowOrders : function(component, event, helper)
    {
        component.set("v.flowerVarietyMixdRainbwConfirm",[]);
        var mixedOrders = component.get("v.mixedOverView");
        var rainbowOrders = component.get("v.rainbowOverView");
        var rainbowRecords = event.getSource().get("v.name");
        
        if(mixedOrders)
        {
            if(mixedOrders.length > 0)
            {
                component.set("v.flowerVarietyMixdRainbwConfirm",mixedOrders);
                component.set("v.showMixedRecords",true);
                component.set("v.showRainbowRecords",false);
                component.set("v.editMixedRainbowBtn",true);
            }
        }
        if(rainbowOrders)
        {
            var rainbowRecordIndex = event.getSource().get("v.class");
            if(rainbowOrders.length > 0)
            {
                component.set("v.mixedRainbowBoxNo",rainbowRecords['numberofboxes']);
                component.set("v.rainbowBunchesNo",rainbowRecords['BunchNumber']);
                component.set("v.flowerVarietyMixdRainbwConfirm",rainbowRecords['bunchVariety']);
                component.set("v.showRainbowRecords",true);
                component.set("v.showMixedRecords",false);
                component.set("v.editMixedRainbowIndex",rainbowRecordIndex);
                component.set("v.editMixedRainbowBtn",true);
                
            }
        }
        component.set("v.mixedRainbwTab","selectedVarities")
    },
    consumableLookupEvent : function(component, event, helper)
    {
        var evnt = event.getParam("searchString");
        var orderProd = component.get("v.orderproductConsumableRecord");
        
        if(evnt!=null)
        {
            for(var x in evnt)
            {
                console.log(x+' '+evnt[x])
            }
            if(evnt.hasOwnProperty('Family__c'))
            {
                if(evnt.Family__c  == 'Sleeves')
                {
                    var sleeves={};
                    sleeves['Name']=evnt.Name;
                    sleeves['Id']=evnt.Id;
                    component.set("v.orderproductConsumable.Sleeve_Type__r",sleeves); 
                    component.set("v.orderproductConsumable.Sleeve_Type__c",evnt.Id); 
                    if(orderProd.Farm_Quantity__c)
                    {
                      	component.set("v.orderproductConsumable.Sleeve_Quantity__c",parseInt(orderProd.Farm_Quantity__c)/parseInt(orderProd.Bunching__c))  
                    }
                    
                }
                else if(evnt.Family__c  == 'Flower Food')
                {
                    var flwFood={};
                    flwFood['Name']=evnt.Name;
                    flwFood['Id']=evnt.Id;
                    component.set("v.orderproductConsumable.Flower_Food__r",flwFood);
                    component.set("v.orderproductConsumable.Flower_Food__c",evnt.Id);
                    if(orderProd.Farm_Quantity__c)
                    {
                        component.set("v.orderproductConsumable.Flower_Food_Quantity__c",parseInt(orderProd.Farm_Quantity__c)/parseInt(orderProd.Bunching__c))
                    }
                }
                else if(evnt.Family__c  == 'Tags')
                {
                    var tag={};
                    tag['Name']=evnt.Name;
                    tag['Id']=evnt.Id;
                    component.set("v.orderproductConsumable.Tags__r",tag);
                    component.set("v.orderproductConsumable.Tags__c",evnt.Id)
                    if(orderProd.Farm_Quantity__c)
                    {
                        component.set("v.orderproductConsumable.Tags_Quantity__c",parseInt(orderProd.Farm_Quantity__c)/parseInt(orderProd.Bunching__c));
                    }
                    
                }
                else if(evnt.Family__c == 'Boxes Roses' || evnt.Family__c == 'Boxes Lillies')
                {
                    var boxtype={};
                    boxtype['Name']=evnt.Name;
                    boxtype['Id']=evnt.Id;
                    component.set("v.orderproductConsumable.Box_Type__r",boxtype);
                    component.set("v.orderproductConsumable.Box_Type__c",evnt.Id);
                }
            }
            else if(evnt.hasOwnProperty('label'))
            {
                if(evnt.label == 'Sleeve Type Name')
                {
                   component.set("v.orderproductConsumable.Sleeve_Type__c",'');
                }
                else if(evnt.label =="Flower Food Name")
                {
                    component.set("v.orderproductConsumable.Flower_Food__c",'');
                }
                else if(evnt.label =="Tag Name")
                {
                    component.set("v.orderproductConsumable.Tags__c",'');
                }
                else if(evnt.label =="Box Type")
                {
                    component.set("v.orderproductConsumable.Box_Type__c",'');
                }
            }
        
        }
        
        
    },
    updateSleeveQty : function(component, event, helper)
    {
        var sleeveQty = event.getSource()
        var orderProduct = component.get("v.orderproductConsumableRecord");
        if((orderProduct.Farm_Quantity__c == null || orderProduct.Farm_Quantity__c==0) && sleeveQty.get("v.value")>0)
        {
            sleeveQty.set("v.errors", [{message:"Make sure you have captured confirmed quantity"}]);
        }
        else
        {
           sleeveQty.set("v.errors", null);
        }
        for(var x in orderProduct)
        {
            console.log(x+' '+orderProduct[x]);
        }
    },
    saveConsumable : function(component, event, helper)
    {
        
        var farmTabselect=component.find("farmTabselection");
        farmTabselect.get("v.selectedTabId");
        var selectedTabOption = component.find(farmTabselect.get("v.selectedTabId"));
        var orderProd;
        if(selectedTabOption.get('v.title') == 'Awaiting')
        {
            orderProd=component.get("v.orderproductList");
        }
        else if(selectedTabOption.get('v.title') == 'AwaitingOverview')
        {
            orderProd=component.get("v.orderproductListOverview");
        }
        else if(selectedTabOption.get('v.title') == 'ConfirmedUpdate') 
        {
            orderProd=component.get("v.confirmedOrderUpdateList");
        }
       
        var record = component.get("v.orderproductConsumable");
        
        
        for(var ovr in orderProd)
        {
            for(var ordprod in orderProd[ovr].orderProdRec)
            {
                var orderProdRcd={};
                //console.log(orderProd[ovr].orderProdRec[ordprod]);
                if(orderProd[ovr].orderProdRec[ordprod].orderProductId == record.Id)
                {
                    for(var ordP in orderProd[ovr].orderProdRec[ordprod].orderProduct)
                    {
                        if(record.hasOwnProperty(ordP))
                        {
                            orderProdRcd[ordP]=record[ordP];
                        }
                        else
                        {
                            for(var rcd in record)
                            {
                                if(!orderProdRcd.hasOwnProperty(rcd))
                                {
                                    orderProdRcd[rcd] = record[rcd];
                                }
                            }
                            orderProdRcd[ordP]=orderProd[ovr].orderProdRec[ordprod].orderProduct[ordP];
                        }
                    }
                    
                    orderProd[ovr].orderProdRec[ordprod]['orderProduct']=orderProdRcd;
                }
               
            }     
        }
        if(selectedTabOption.get('v.title') == 'Awaiting')
        {
            console.log(orderProd)
            component.set("v.orderproductList",orderProd);
        }
        else if(selectedTabOption.get('v.title') == 'AwaitingOverview')
        {
            console.log(orderProd)
            component.set("v.orderproductListOverview",orderProd);
        }
        else if(selectedTabOption.get('v.title') == 'ConfirmedUpdate')
        {
             console.log(orderProd)
            component.set("v.confirmedOrderUpdateList",orderProd);
            //helper.updateOrderProductWithConsumables(component,record);
        }
        var sleeveTypeError=component.find("sleeveTypeqty");
        console.log( sleeveTypeError.get("v.errors"));
        console.log(typeof sleeveTypeError.get("v.errors"));
        console.log( sleeveTypeError.get("v.errors"));
        if(typeof sleeveTypeError.get("v.errors") == 'object')
        {
            if(Array.isArray(sleeveTypeError.get("v.errors")))
            {
              if(sleeveTypeError.get("v.errors").length==0)
              {
                  component.set("v.openConsumables",false);
              }
            }
        }
        if(sleeveTypeError.get("v.errors")!=null)
        {
            
        }
        else
        {
            component.set("v.openConsumables",false);
        }
       // 
    },
    saveConsumableToOrder: function(component, event, helper)
    {
        var farmTabselect=component.find("farmTabselection");
        farmTabselect.get("v.selectedTabId");
        var selectedTabOption = component.find(farmTabselect.get("v.selectedTabId"));
        var orderProd;
        if(selectedTabOption.get('v.title') == 'Awaiting')
        {
            orderProd=component.get("v.orderproductList");
        }
        else if(selectedTabOption.get('v.title') == 'AwaitingOverview')
        {
            orderProd=component.get("v.orderproductListOverview");
        }
        else if(selectedTabOption.get('v.title') == 'ConfirmedUpdate') 
        {
            orderProd=component.get("v.confirmedOrderUpdateList");
        }
        var record = component.get("v.orderproductConsumable");
        delete record['Id'];
        for(var ovr in orderProd)
        {
            for(var ordprod in orderProd[ovr].orderProdRec)
            {
                var orderProdRcd={};
                if(orderProd[ovr].orderProdRec[ordprod].orderProduct.Order__c == record.Order__c)
                {
                    for(var ordP in orderProd[ovr].orderProdRec[ordprod].orderProduct)
                    {
                        if(record.hasOwnProperty(ordP))
                        {
                            orderProdRcd[ordP]=record[ordP];
                        }
                        else
                        {
                            for(var rcd in record)
                            {
                                if(!orderProdRcd.hasOwnProperty(rcd))
                                {
                                    orderProdRcd[rcd] = record[rcd];
                                }
                            }
                            orderProdRcd[ordP]=orderProd[ovr].orderProdRec[ordprod].orderProduct[ordP];
                        }
                    }
                    
                    orderProd[ovr].orderProdRec[ordprod]['orderProduct']=orderProdRcd;
                }
               
            }     
        }
        if(selectedTabOption.get('v.title') == 'Awaiting')
        {
            component.set("v.orderproductList",orderProd);
        }
        else if(selectedTabOption.get('v.title') == 'AwaitingOverview')
        {
            console.log(orderProd)
            component.set("v.orderproductListOverview",orderProd);
        }
        else if(selectedTabOption.get('v.title') == 'ConfirmedUpdate')
        {
             console.log(orderProd)
            component.set("v.confirmedOrderUpdateList",orderProd);
            //helper.updateOrderProductWithConsumables(component,record);
        }
        var sleeveTypeError=component.find("sleeveTypeqty");
        if(typeof sleeveTypeError.get("v.errors") == 'object')
        {
            if(Array.isArray(sleeveTypeError.get("v.errors")))
            {
              if(sleeveTypeError.get("v.errors").length==0)
              {
                  component.set("v.openConsumables",false);
              }
            }
        }
        if(sleeveTypeError.get("v.errors")!=null)
        {
            
        }
        else
        {
            component.set("v.openConsumables",false);
        }
    },
    
    closeModel: function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.openVarieties", false);
        component.set("v.openOtherFarmsOrder",false);
        component.set("v.openOrderManagement",false);
        component.set("v.openConsumables",false);
        
    },
    
    likenClose: function(component, event, helper) {
       
        component.set("v.openVarieties", false);
    },
    checkvariety: function(component, event, helper)
    {
        var checkoption =event.getSource();
        var selectedRec = event.getSource().get("v.text");
        var variety = [];
        var existingSelectedVariety = component.get("v.flowerVarietyMixdRainbwConfirm");
        var myArrayTrimmed = [];
        console.log(checkoption.get('v.value'))
        if(checkoption.get('v.value'))
        {
            for(var e in existingSelectedVariety)
            {
                variety.push(existingSelectedVariety[e]);
            }
            variety.push(selectedRec);
            variety.forEach(function(item){
                if(myArrayTrimmed.indexOf(item) ==-1){
                    myArrayTrimmed.push(item);
                }
            })
        }
        else
        {
           for(var e in existingSelectedVariety)
            {
                variety.push(existingSelectedVariety[e]);
            }
            var index = variety.indexOf(selectedRec);
            
            if (index !== -1) {
                variety.splice(index, 1);
            }
            variety.forEach(function(item){
                if(myArrayTrimmed.indexOf(item) ==-1){
                    myArrayTrimmed.push(item);
                }
            })
            
        }
        //if(myArrayTrimmed.length>0)
        //{
            component.set("v.flowerVarietyMixdRainbwConfirm",myArrayTrimmed);
        //}
        
    },
    checkboxSelect: function(component, event, helper) {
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
    selectAll: function(component, event, helper) {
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
    selectAllMixedRainbw: function(component, event, helper) {
        //get the header checkbox value  
        var selectedHeaderCheck = event.getSource().get("v.value");
        // get all checkbox on table with "boxPack" aura id (all iterate value have same Id)
        // return the List of all checkboxs element 
        var getAllId = component.find("mixrnbwbox");
        // If the local ID is unique[in single record case], find() returns the component. not array   
        if(! Array.isArray(getAllId)){
            if(selectedHeaderCheck == true){ 
                component.find("mixrnbwbox").set("v.value", true);
                //component.set("v.selectedCount", 1);
            }else{
                component.find("mixrnbwbox").set("v.value", false);
                //component.set("v.selectedCount", 0);
            }
        }else{
            // check if select all (header checkbox) is true then true all checkboxes on table in a for loop  
            // and set the all selected checkbox length in selectedCount attribute.
            // if value is false then make all checkboxes false in else part with play for loop 
            // and select count as 0 
            if (selectedHeaderCheck == true) {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("mixrnbwbox")[i].set("v.value", true);
                    //component.set("v.selectedCount", getAllId.length);
                }
            } else {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("mixrnbwbox")[i].set("v.value", false);
                    //component.set("v.selectedCount", 0);
                }
            } 
        }  
        
    },
    selectedMixRnBwVarty : function(component, event, helper)
    {
        var getAllId = component.find("mixrnbwbox");
        var variety = [];
        var existingSelectedVariety = component.get("v.flowerVarietyMixdRainbwConfirm");
        for(var e in existingSelectedVariety)
        {
            variety.push(existingSelectedVariety[e]);
        }
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                console.log(getAllId.get("v.name"))
                variety.push(getAllId.get("v.text"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {
                     console.log(getAllId[i].get("v.name"))
                    variety.push(getAllId[i].get("v.text"));
                }
            }
        } 
        if(variety.length>0)
        {
            /*var selectvarty = component.find("selectVariety");
             $A.util.addClass(selectvarty, 'slds-show');
             $A.util.removeClass(selectvarty, 'slds-hide');*/
            //component.set("v.flowerVarietyMixdRainbwConfirm",variety);
            component.set("v.mixedRainbwTab","selectedVarities")
            console.log(variety);
            var selectOptions=component.find("mixrnbwbox")
            for(var x in selectOptions)
            {
                if(selectOptions[x].get('v.value'))
                {
                    selectOptions[x].set("v.value",false);
                }
            }
                
        }
    },
    changeMixedRainbowQty : function(component, event, helper)
    {
       var result = event.getSource();
       var record = result.get("v.labelClass");
       var inputQty = result.get("v.value");
       var mixedBox = component.get("v.flowerVarietyMixdRainbwConfirm");
       var totalAllocated=0;
        for(var x in mixedBox)
        {
            for(var y in mixedBox[x])
            {
                 console.log(y+' '+mixedBox[x][y]);
                if(typeof mixedBox[x][y].Farm_Quantity__c != 'undefined')
                {
                    console.log(mixedBox[x][y].Farm_Quantity__c)
                    totalAllocated += parseInt(mixedBox[x][y].Farm_Quantity__c);
                }
                
            }
        }
        component.set("v.mixrainbowVarietyRemainQty",totalAllocated)
		console.log(totalAllocated)        
    },
    confirmedOrdersOverview : function(component, event, helper)
    {
        //component.set("v.orderproductListOverview",null);
            var orderprod = [];
        // get all checkboxes 
        // Check if box is blank
        var boxValueStatus = false;
        var confirmedValueStatus = false;
        var getAllId = component.find("boxPack");
       
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                console.log(getAllId.get("v.name"))
               
                orderprod.push(getAllId.get("v.text"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {
                     console.log(getAllId[i].get("v.name"))
                     var rcd = getAllId[i].get("v.name").Boxes__c;
                    if(getAllId[i].get("v.name").Farm_Quantity__c==null)
                    {
                        confirmedValueStatus = true;
                    }
                    else
                    {
                        confirmedValueStatus = false;
                        if( getAllId[i].get("v.name").Boxes__c==null && getAllId[i].get("v.name").Number_Of_Boxes__c==null)
                        {
                            boxValueStatus = true;
                        }
                        else
                        {
                            if(getAllId[i].get("v.name").Farm_Quantity__c > 0 && (getAllId[i].get("v.name").Boxes__c<1 && getAllId[i].get("v.name").Number_Of_Boxes__c==null))
                            {
                                 boxValueStatus = true;
                            }
                            else
                            {
                                boxValueStatus = false;
                            }
                            
                        }
                    }
                    
                        console.log(rcd);
                    
                    orderprod.push(getAllId[i].get("v.text"));
                }
            }
        } 
        
        // call the helper function and pass all selected record id's.
        var allValid = component.find('farmqtyconfirm')
        var errVal = false;
        if(allValid!=null)
        {
            for(var x=0; x<allValid.length; x++)
            {
                if(allValid[x].get("v.errors")!=null)
                {
                    if(typeof allValid[x].get("v.errors")[0] != 'undefined')
                    {
                        if(typeof allValid[x].get("v.errors")[0] == 'object')
                        {
                            errVal = true;
                        }
                    }
                }
            }
        }
        if (errVal) {
            
        } else {
            if(orderprod.length>0)
            {
                console.log(orderprod);
                var orderProdWrap=component.get("v.orderproductList");
                console.log(orderProdWrap);
                var orderProdWrapArry =[];
               
                var wraparry=[];
                for(var x in orderProdWrap )
                {
                    var neworderProdWrap = {};
                    var overviewArray = [];
                   
                    for(var y in orderProdWrap[x].orderProdRec)
                    {
                        if(orderprod.indexOf(orderProdWrap[x].orderProdRec[y].orderProduct.Id)>-1)
                        {
                            neworderProdWrap['Opportunity']=orderProdWrap[x].Opportunity;
                            console.log(orderProdWrap[x].orderProdRec[y])
                            overviewArray.push(orderProdWrap[x].orderProdRec[y]);
                        }
                    }
                    if(neworderProdWrap.Opportunity!=null)
                    {
                        neworderProdWrap['orderProdRec']=overviewArray;
                        orderProdWrapArry.push(neworderProdWrap);
                    }
                }
				console.log(orderProdWrapArry);
                if(confirmedValueStatus)
                {
                    helper.alertActionStatus('','Make sure confirmed Qty has a value','error')
                }
                else
                {
                    if(boxValueStatus)
                    {
                        helper.alertActionStatus('','Make sure Box has a value','error')
                    }
                    else
                    {
                        
                        console.log(orderProdWrapArry);
                        component.set("v.orderproductListOverview",orderProdWrapArry);
                        component.set("v.tabId","confirmationOverview");
                    }
                }
                
                 
            }
            else
            {
                helper.alertActionStatus('Orders Selection','Make sure you have selected the Orders to Confirm','error')
            }
            
        }
    },
    //For Delete selected records 
    updateSelectedOrders: function(component, event, helper) {
        // create var for store record id's for selected checkboxes  
        var orderprod = [];
        // get all checkboxes 
        var getAllId = component.find("boxPack");
       
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                console.log(getAllId.get("v.name"))
                orderprod.push(getAllId.get("v.text"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {
                     console.log(getAllId[i].get("v.name"))
                    orderprod.push(getAllId[i].get("v.text"));
                }
            }
        } 
        // call the helper function and pass all selected record id's.
        var allValid = component.find('farmqtyoverview')
        var errVal = false;
        if(allValid!=null)
        {
            for(var x=0; x<allValid.length; x++)
            {
                if(allValid[x].get("v.errors")!=null)
                {
                    if(typeof allValid[x].get("v.errors")[0] != 'undefined')
                    {
                        if(typeof allValid[x].get("v.errors")[0] == 'object')
                        {
                            errVal = true;
                        }
                    }
                }
            }
        }
        if (errVal) {
            
        } else {
            if(orderprod.length>0)
            {
               helper.updateSelectedOrdersHelper(component, event,orderprod); 
               component.set("v.OrderConfirmationspinner",true);
            }
            else
            {
                helper.alertActionStatus('Orders Selection','Make sure you have selected the Orders to Confirm','error')
            }
           
        }
        
        
    },
    updateConfirmedorderController : function(component, event, helper)
    {
         var orderprod = [];
        // get all checkboxes 
        // Check if box is blank

        var getAllId = component.find("boxPack2");
       
        // If the local ID is unique[in single record case], find() returns the component. not array
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                console.log(getAllId.get("v.name"))
               
                orderprod.push(getAllId.get("v.text"));
            }
        }else{
            // play a for loop and check every checkbox values 
            // if value is checked(true) then add those Id (store in Text attribute on checkbox) in order var.
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {

                    orderprod.push(getAllId[i].get("v.text"));
                }
            }
        } 
        if(orderprod.length>0)
        {
            var orderProdWrap=component.get("v.confirmedOrderList");
            var orderProdWrapArry =[];
            for(var x in orderProdWrap )
            {
                for(var y in orderProdWrap[x].orderProdRec)
                {
                    if(orderprod.indexOf(orderProdWrap[x].orderProdRec[y].orderProduct.Id)>-1)
                    {
                        orderProdWrapArry.push(orderProdWrap[x].orderProdRec[y].orderProduct);
                    }
                }
                
            }
            helper.updateConfirmedOrders(component, event,orderProdWrapArry);
        }
        else
        {
            helper.alertActionStatus('Orders Selection','Make sure you have selected the Orders to update','error')
        }
       // 
    },
    fetchOtherFarmsOrder : function(component, event, helper)
    {
        var orderproduct=event.getSource().get("v.name");
        console.log(orderproduct)
        var inventoryId = orderproduct.Inventory__c;
        console.log(orderproduct.Order__c)
        console.log(orderproduct.Name)
        component.set("v.openOtherFarmsOrder",true);
        helper.fetchOtherFarmsOrders(component,orderproduct);
    },
    changeQuantity : function(component, event, helper)
    {
        component.set("v.totalConfirmed",null)
        var styleUp=event.getSource();
        var qty=event.getSource().get("v.name");
        var overallIndex = event.getSource().get("v.class");
        var frmQty=event.getSource().get("v.value"); 
        var totalConfirmed =0;
        var rows=component.get("v.orderproductList");
        var orderprdIndex = event.getSource().get("v.title");
        if(qty.orderProduct.hasOwnProperty('Farm_Quantity__c') && qty.orderProduct.hasOwnProperty('Pack_rates__c'))
        {
            let numberOfBoxes = Math.floor(parseInt(qty.orderProduct.Farm_Quantity__c)/parseInt(qty.orderProduct.Pack_rates__c));
            let boxes = component.find('boxes');
            for(var row in rows)
            {
                for(var x in rows[row]['orderProdRec'])
                {
                    if(rows[row]['orderProdRec'][x]['orderProduct']['Farm_Quantity__c']!=null)
                    {
                        totalConfirmed =parseInt(totalConfirmed) + parseInt(rows[row]['orderProdRec'][x]['orderProduct']['Farm_Quantity__c']);
                    }
                } 
                if(row == overallIndex)
                {
                    for(var x in rows[row]['orderProdRec'])
                    {
                        if(x == orderprdIndex)
                        {
                            rows[row]['orderProdRec'][x]['orderProduct']['Boxes__c'] = numberOfBoxes;
                        }
                    }
                }
            }
            component.set("v.orderproductList",rows);
        }
        
        if(totalConfirmed)
        {
            component.set("v.totalConfirmed",totalConfirmed);
        }
        
       
        if(qty.availableStock < frmQty)
        {
            //$A.util.addClass(styleUp, 'input-style-danger');
            //event.getSource().set("v.errors", [{message:"Quantity entered is beyond the forecast quantity " + qty.availableStock}]);
        }
        else
        {
            //$A.util.removeClass(styleUp, 'input-style-danger');
            //event.getSource().set("v.errors", null);
        }
        var orderProd =qty['orderProduct'];
        var consumable =component.get("v.orderproductConsumable");
        var sleeves = component.get("v.orderproductConsumable.Sleeve_Type__c"); 
        var flowerFood = component.get("v.orderproductConsumable.Flower_Food__c");
        var tags = component.get("v.orderproductConsumable.Tags__c");
        if(component.get("v.orderproductConsumable.Sleeve_Type__c")!=null)
        {
            component.set("v.orderproductConsumable.Sleeve_Quantity__c",parseInt(frmQty)/parseInt(orderProd.Bunching__c))
        }
        if(component.get("v.orderproductConsumable.Flower_Food__c")!=null)
        {
            component.set("v.orderproductConsumable.Flower_Food_Quantity__c",parseInt(frmQty)/parseInt(orderProd.Bunching__c))
        }
        if(component.get("v.orderproductConsumable.Tags__c")!=null)
        {
            component.set("v.orderproductConsumable.Tags_Quantity__c",parseInt(frmQty)/parseInt(orderProd.Bunching__c))
        }
       
        
        
       /*if(frmQty==qty.orderProduct.Quantity__c)
        {
            $A.util.removeClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-danger');
            $A.util.addClass(styleUp, 'input-style-success');
        }
       if(frmQty<qty.orderProduct.Quantity__c)
        {
            $A.util.addClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-success');
            $A.util.removeClass(styleUp, 'input-style-danger');
        }

        
        if(frmQty>qty.orderProduct.Quantity__c)
        {
            $A.util.removeClass(styleUp, 'input-style-warning');
            $A.util.removeClass(styleUp, 'input-style-success');
            $A.util.addClass(styleUp, 'input-style-danger');
            event.getSource().set("v.errors", [{message:"Quantity entered is beyond the requested " + qty}]);
        }
        else
        {
            event.getSource().set("v.errors", null);
        }*/
    },
    changePackRate : function(component, event, helper)
    {
        var rows=component.get("v.orderproductList");
        var orderprdRecd=event.getSource().get("v.name");
        var overallIndex = event.getSource().get("v.class");
        if(orderprdRecd.orderProduct.hasOwnProperty('Farm_Quantity__c') && orderprdRecd.orderProduct.hasOwnProperty('Pack_rates__c'))
        {
            let numberOfBoxes = Math.floor(parseInt(orderprdRecd.orderProduct.Farm_Quantity__c)/parseInt(orderprdRecd.orderProduct.Pack_rates__c));
            let boxes = component.find('boxes');
            var orderprdIndex = event.getSource().get("v.title");
           
            for(var row in rows)
            {
                if(row == overallIndex)
                {
                    for(var x in rows[row]['orderProdRec'])
                    {
                        if(x == orderprdIndex)
                        {
                            rows[row]['orderProdRec'][x]['orderProduct']['Boxes__c'] = numberOfBoxes;
                        }
                    }
                }
            }
            component.set("v.orderproductList",rows);
        }
    },
    addQuanityValue : function(component, event, helper)
    {
        var styleUp=event.getSource();
        var records = styleUp.get("v.labelClass");
        var enteredQty= styleUp.get("v.value");
        var rows=component.get("v.inventoryWrapper");
        var requestedQty=component.get("v.requestedStems");
        var totalQuantity=0;
        for(var row=0; row<rows.length; row++)
        {
            totalQuantity += rows[row]['quantity'];
        }
        var availableQty=records.Available_Quantity__c
        console.log(enteredQty)
        /*if(totalQuantity<requestedQty)
        {
            $A.util.addClass(styleUp, 'input-style-success');
            $A.util.removeClass(styleUp, 'input-style-danger');
        }
        
        
        if(totalQuantity>requestedQty)
        {
            $A.util.removeClass(styleUp, 'input-style-success');
            $A.util.addClass(styleUp, 'input-style-danger');
            event.getSource().set("v.errors", [{message:"Quantity entered is beyond the requested " + requestedQty}]);
        }
        else
        {
            event.getSource().set("v.errors", null);
        }
        
        if(enteredQty>availableQty)
        {
            $A.util.removeClass(styleUp, 'input-style-success');
            $A.util.addClass(styleUp, 'input-style-danger');
            event.getSource().set("v.errors", [{message:"Quantity entered is beyond the available quantity " + availableQty}]);
        }
        else
        {
            event.getSource().set("v.errors", null);
        }*/
    },
   
    openCommentDialog : function(component, event, helper)
    {
        /*component.set("v.orderProdComment", null)
        var records=event.getSource().get("v.name");
        
        if(records.hasOwnProperty('Comments__c'))
        {
           //component.set("v.orderProdComment",records.Comments__c)
        }
        
        component.set("v.orderproductRecord",records);
        component.set("v.openComment",true);*/
    },
    saveComment : function(component, event, helper)
    {
        helper.updateOrderProductComment(component,event);
    },
    saveReminderDate : function(component, event, helper)
    {
        helper.updateReminderDate(component,event);
    },
    closeCommentModel : function(component, event, helper)
    {
       
        component.set("v.openComment",false);
    },
    
    processData : function(component, event, helper) 
    {
        component.set("v.loadingSpinner",true);
        var flowerVariety = component.get("v.flowerVarietyMixdRainbwConfirm");
        var allText = component.get("v.readCSVData");
        if(allText)
        {
            var allTextLines = allText.split(/\r\n|\n/);
            var headers = allTextLines[0].split('\t');
            var lines = [];
            for (var i = 1; i < allTextLines.length; i++) 
            {
                var data = allTextLines[i].split('\t');
                if (data.length == headers.length) 
                {
                    var tarr = [];
                    var prodObj = {};
                    var flowerVariety = {};
                    for (var j = 0; j < headers.length; j++) 
                    {
                        prodObj['Name'] = data[0];
                        prodObj['Bunching__c'] = data[1];
                        prodObj['Pack_rates__c'] = data[2];
                        prodObj['Farm_Quantity__c'] = data[4];
                        tarr.push(data[j]);
                    }
                    flowerVariety["flowerVrty"] = prodObj;
                    lines.push(flowerVariety);
                }
            }
            //helper.fetchFlowerVarietyLKUP(component,lines)
           component.set("v.flowerVarietyMixdRainbwConfirm",lines);
            console.log(lines);
        }
    },
    
    populateDefaultProduct : function(component,event,helper)
    {
        let products = component.get("v.productRecord");
        let productArray = [];
        let prodObj = {};
        products.push(prodObj);
        component.set("v.productRecord",products);
    },
    handleProductEvent: function(component,event,helper)
    {
        var floweVarietyRecords = component.get("v.flowerVarietyMixdRainbwConfirm");
        var product = event.getParam("searchString");
        var recordIndex = event.getParam("recordIndex");
        for(var x in floweVarietyRecords)
        {
            if(x == recordIndex)
            {
                if(product.hasOwnProperty('flowerVrty'))
                {
                    if(product['flowerVrty']['Name'] && floweVarietyRecords[x]['flowerVrty']['Name'])
                    {
                        if(product['flowerVrty']['Name'])
                        {
                            floweVarietyRecords[x]['flowerVrty']['Name'] = product['flowerVrty']['Name'];
                            floweVarietyRecords[x]['flowerVrty']['Id'] = product['flowerVrty']['Id'];
                            floweVarietyRecords[x]['flowerVrty']['Flower_Code__c'] = product['flowerVrty']['Flower_Code__c'];
                            floweVarietyRecords[x]['flowerVrty']['Product__c'] = product['flowerVrty']['Product__c'];
                            floweVarietyRecords[x]['flowerVrty']['Farms__c'] = product['flowerVrty']['Farms__c'];
                            floweVarietyRecords[x]['availableQuantity'] = product['availableQuantity'];
                            floweVarietyRecords[x]['inventory'] = product['inventory'];
                            
                        }
                    }
                    /*else
                    {
                        productRecords[x]['Name'] = product['Name'];
                        productRecords[x]['ProductId'] = product['Product__c'];
                        productRecords[x]['FarmVarietyId'] = product['Id'];
                        productRecords[x]['FlowerId'] = product['Flower_Variety__c']; 
                    }*/
                }
            }
        }
        component.set("v.flowerVarietyMixdRainbwConfirm",floweVarietyRecords);
        component.set("v.loadingSpinner",false);
    },
    handleFilesChange : function(component,event,helper)
    {
        var files = component.get("v.fileToBeUploaded");
        if (files && files.length > 0) {
            var file = files[0][0];
            var reader = new FileReader();
            reader.onloadend = function() 
            {
                var dataURL = reader.result;
                var content = dataURL.match(/,(.*)$/)[1];
                var records = helper.decodeBase64(content).split(/\r\n|\n/);
                var productRecords = [];
                for(var x in records)
                {
                    if(x>0)
                    {
                        if(records[x].split(",")[0].length>0)
                        {
                            var prodObj = {};
                            var flowerVariety = {};
                            prodObj['Name'] = records[x].split(",")[0];
                            prodObj['Bunching__c'] = records[x].split(",")[1];
                            prodObj['Pack_rates__c'] = records[x].split(",")[2];
                            prodObj['Farm_Quantity__c'] = records[x].split(",")[4];
                            flowerVariety["flowerVrty"] = prodObj;
                            productRecords.push(flowerVariety);
                        }
                    }
                }
                component.set("v.flowerVarietyMixdRainbwConfirm",productRecords);
                
            }
            reader.readAsDataURL(file);
        }
        else{
            helper.hide(component,event);
        }
    },
    exportTableToCSV : function(component, event, helper) {
        var csv = [];
        var rows = document.querySelectorAll("table#farmProductDetails tr");
        
        for (var i = 0; i < rows.length; i++) {
            var row = [], cols = rows[i].querySelectorAll("td, th");
            
            for (var j = 0; j < cols.length; j++) 
                row.push(cols[j].innerText);
            
            csv.push(row.join(","));        
        }
        
        // Download CSV file
        helper.downloadCSV(csv.join("\n"), 'Product_Template.csv');
    },
})