({
    doInit: function(component, event, helper) {      
        // Fetch the order list from the Apex controller   
        helper.getRunningFunction(component, "onLoad");
    }, 
    
    getInput:   function(component, event, helper)   
    {
        helper.getRunningFunction(component, "buttonClick");
        
    }, 
    
    printOrderLabelNormal: function(component, event, helper) 
    { 
       // var ctarget = event.currentTarget;
        //var id_str = ctarget.dataset.value;
       var orderProd = event.getSource().get("v.name");
        console.log('Normal Label');
        console.log(JSON.stringify(orderProd));
        console.log(orderProd);
        helper.getTheSelectedOrder(component, component.get("v.selectedProds"), orderProd);
    }, 
    
    printOrderLabelMerged: function(component, event, helper) 
    { 
        console.log('Merged Label');
        var emptyValue;
        //component.set("v.pdfUrl",   '/apex/ExportBoxLabel?qurl=');
        var pList = event.getSource().get("v.name");
        console.log(pList[0]);
        helper.getTheSelectedOrder(component, pList, pList[0]);
    }, 
    
    cancelPopup: function(component, event, helper) 
    {
        component.set("v.pdfUrl",   '');
        
    },
    closeDetails: function(component, event, helper)
    {
        component.set("v.isAdditionalDetails",false);
    },
    openDetailPopup: function(component, event, helper)
    {
        component.set("v.subaccountname",'');
        component.set("v.typeofmixedorder",'');
        var orderprods = event.getSource().get("v.name");
        component.set("v.selectedOrderProductsList",orderprods);
        if(Array.isArray(orderprods))
        {
            for(var x in orderprods)
            {
                if(orderprods[x].hasOwnProperty('Sub_Account__c'))
                {
                    component.set("v.subaccountname",orderprods[x]["Sub_Account__c"]);
                }
                if(orderprods[x].hasOwnProperty('Type_of_Mixed_Order__c'))
                {
                    component.set("v.typeofmixedorder",orderprods[x]["Type_of_Mixed_Order__c"]);
                }
            }
        }
        else
        {
            if(orderprods.hasOwnProperty('Sub_Account__c'))
            {
                component.set("v.subaccountname",orderprods["Sub_Account__c"]);
            }
            if(orderprods.hasOwnProperty('Type_of_Mixed_Order__c'))
            {
                component.set("v.typeofmixedorder",orderprods["Type_of_Mixed_Order__c"]);
            }
        }
        
        component.set("v.isAdditionalDetails",true);
    },
    addDetails : function(component, event, helper)
    {
		var orderprods = component.get("v.selectedOrderProductsList");
        console.log(orderprods);
        if(Array.isArray(orderprods))
        {
            for(var x in orderprods)
            {
                if(component.get("v.subaccountname")!=null)
                {
                    orderprods[x]["Sub_Account__c"]=component.get("v.subaccountname");
                }
                if(component.get("v.typeofmixedorder")!=null)
                {
                    orderprods[x]["Type_of_Mixed_Order__c"] = component.get("v.typeofmixedorder");
                }
            }
        }
        else
        {
            if(component.get("v.subaccountname")!=null)
            {
                orderprods["Sub_Account__c"]=component.get("v.subaccountname");
            }
            if(component.get("v.typeofmixedorder")!=null)
            {
                orderprods["Type_of_Mixed_Order__c"] = component.get("v.typeofmixedorder");
            }
        }
        component.set("v.selectedOrderProductsList",orderprods);
        helper.updateAdditionalDetails(component);
    }
    
    
})