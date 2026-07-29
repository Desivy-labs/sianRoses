({
    
    previewRecords: function(component, event, helper) {
        
        console.log(component.find("expdate").get("v.value"));
        var flowerVarietyId = component.get("v.flowerVarietyId");
        var selectedDate = component.find("expdate").get("v.value");
        
        
        var action = component.get("c.getSpecificDateRecords");
        action.setParams({
            "setDate":selectedDate,
            "flowerVarietyId":flowerVarietyId
        });
        
        action.setCallback(this, function(response){
            
            var status = response.getState();
            console.log(status);
            var storeResponse = response.getReturnValue();
            component.set("v.Inventory",storeResponse);
            console.log(response.getReturnValue())           
            
        });
        $A.enqueueAction(action);
        
    },
    doInit : function(component, event)
    {
        var currentDate=new Date().toJSON().slice(0,10);
        component.set('v.searchDate', currentDate);
        
        
        var action=component.get("c.getVariety");
        action.setCallback(this,function(a)
                           {
                               component.set("v.Inventory",a.getReturnValue());
                               console.log(a.getReturnValue())
                               
                           });
        $A.enqueueAction(action);
        
    },
    saveRecords: function(component, event)
    {
        console.log(component.get("v.Inventory"));
        var inventoryWrapper = component.get("v.Inventory");
        console.log(JSON.stringify(inventoryWrapper));
        var action = component.get('c.saveInventories');
        action.setParams({"wrpinv": JSON.stringify(inventoryWrapper)});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                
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
        
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : 'Details Saved', 
            'message' : 'Sucessfully.' 
        }); 
        showToast.fire(); 
        
        // location.reload();
        
    },
    openModel: function(component, event, helper) {
        
        // for Display Model,set the "isOpen" attribute to "true"
        // actualvar
        //event.getSource().get("v.name")
        
        var gName=event.getSource().get("v.name");
        console.log(JSON.stringify(gName));
        console.log(JSON.stringify(gName.inventory))
        component.set("v.inventoryObject",gName.inventory);
        
        
        console.log('NNAME');
        console.log(gName.inventory);
        console.log(gName.actualvar); 
        console.log(gName.excess);
        
        var dif=gName.actualvar-gName.excess;
        
        console.log(dif);
        component.set('v.difference',dif);
        
        component.set("v.isOpen", true);
        
        // return dif;
        //
    },
    
    close: function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.isOpen", false);
    },
    
    saveClose: function(component, event, helper)
    {
        var diff=component.get('v.difference');
        
        console.log(component.get("v.searchDate"));
        var reconcileDate = component.get("v.searchDate");
        
        var rejectAnalysis= {};
        console.log(component.get("v.rejects").Bot__c);
        var inventory=component.get("v.inventoryObject");
        var reject = component.get("v.rejects");
        
        var sumRejects=0;
        
        
        for(var x in reject)
        {
            console.log(x+' = '+reject[x]);
            console.log('Flower=='+ inventory.FlowerId);
            rejectAnalysis[x]=reject[x];
            rejectAnalysis['Flower_Variety__c'] = inventory.FlowerId;
            rejectAnalysis['Type_of_Rejects__c']='Pack House';
            // rejectAnalysis['Warehouse__c'] = inventory.Warehouse__c;
            rejectAnalysis['Farm__c'] = inventory.Farm;
            rejectAnalysis['Packhouse_Reconciliation_Date__c'] = reconcileDate;
            rejectAnalysis['Greenhouse__c'] = inventory.greenhouseId;
            sumRejects=parseInt(sumRejects+rejectAnalysis[x]);
            
            
        }
        console.log(' Sum = '+sumRejects);
        console.log(' dif = '+diff);
        
        
        
        var action=component.get("c.saveReject");
        action.setParams({"Rejects":rejectAnalysis});
        action.setCallback(this,function(a)
                           {
                               //component.set("v.Inventory",a.getReturnValue());
                           });
        $A.enqueueAction(action);
        
        
        var showToast = $A.get("e.force:showToast"); 
        showToast.setParams({ 
            'title' : 'Pest and Diseases Saved!', 
            'message' : 'Sucessfully.' 
        }); 
        showToast.fire(); 
        
        
        component.set("v.isOpen", false);
        
        /* 
         if(sumRejects==diff)
       {
       do above
       }
        
        if(sumRejects!=diff)
       { 
           document.getElementById("error").innerHTML="<span style='color: red;'><b>Quantity of PD & Others is not Equal to Difference between Actual Variance and Return to Cold Store: PD & Others="+sumRejects+",Difference="+diff+"</b></span>";
           event.preventDefault();
           //console.log('Error');
       } 
       */
        
        
    },
    flowerVaietyLookEvent :function (component, event,helper)
    {
        var evnt = event.getParam("searchString");
        if(evnt)
        {
            component.set("v.flowerVarietyId", evnt.Id)
        }
        
        
    },
})