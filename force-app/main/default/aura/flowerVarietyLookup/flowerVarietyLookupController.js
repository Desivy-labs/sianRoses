({
    
    myAction : function(component, event, helper) {
        
    },
    existingFlowerRecords :function(component, event, helper)
    {   
        if(component.get("v.existingRecord") !=null)
        {
            var compEvent = component.getEvent("lookupFlowerVariety");
            compEvent.setParams({"searchString" : component.get("v.existingRecord") });  
            // fire the event  
            compEvent.fire();
        }
        
    },
    selectFlowerVariety : function(component, event, helper)
    {      
        var index=event.currentTarget.getAttribute('data-Index');
        var flowerRecord = component.get("v.listOfSearchRecords")[index];
        var flowerObject = {};
        flowerObject['Id'] = flowerRecord.Id;
        flowerObject['Name'] = flowerRecord.Name;
        flowerObject['Flower_Length__c'] = flowerRecord.Flower_Length__c;
        flowerObject['Variety_Name__c'] = flowerRecord.Variety_Name__c;
        flowerObject['Product__c'] = flowerRecord.Product__c;
        flowerObject['recordIndex'] = component.get("v.recordIndex");
        
        component.set("v.flowerVarietyObj",flowerObject);
        var compEvent = component.getEvent("lookupFlowerVariety");
        compEvent.setParams({"searchString" : flowerObject });  
        // fire the event  
        compEvent.fire();
    },
    keyPressController : function(component, event, helper) {
        // get the search Input keyword   
        var getInputkeyWord = component.get("v.SearchKeyWord");
        // check if getInputKeyWord size id more then 0 then open the lookup result List and 
        // call the helper 
        // else close the lookup result List part.   
        if( getInputkeyWord.length > 0 ){
            var forOpen = component.find("searchRes");
            $A.util.addClass(forOpen, 'slds-is-open');
            $A.util.removeClass(forOpen, 'slds-is-close');
            helper.searchHelper(component,event,getInputkeyWord);
        }
        else{  
            component.set("v.listOfSearchRecords", null ); 
            var forclose = component.find("searchRes");
            $A.util.addClass(forclose, 'slds-is-close');
            $A.util.removeClass(forclose, 'slds-is-open');
        }
        
    },
    
    // function for clear the Record Selaction 
    clear :function(component,event,heplper){
        
        var pillTarget = component.find("lookup-pill");
        var lookUpTarget = component.find("lookupField"); 
        
        $A.util.addClass(pillTarget, 'slds-hide');
        $A.util.removeClass(pillTarget, 'slds-show');
        
        $A.util.addClass(lookUpTarget, 'slds-show');
        $A.util.removeClass(lookUpTarget, 'slds-hide');
        
        component.set("v.SearchKeyWord",null);
        component.set("v.listOfSearchRecords", null );
        var flowerObject = {};
        flowerObject['recordIndex'] = component.get("v.recordIndex");
        console.log(flowerObject)
        var compEvent = component.getEvent("lookupFlowerVariety");
        compEvent.setParams({"searchString" : flowerObject });  
        // fire the event  
        compEvent.fire();
        
    },
    
    // This function call when the end User Select any record from the result list.   
    handleComponentEvent : function(component, event, helper) {
        // get the selected Account record from the COMPONETN event 	 
        var selectedEvent = event.getParam("searchString");
			if(selectedEvent.hasOwnProperty('Id'))
            {
                component.set("v.selectedRecord" , selectedEvent); 
                
                var forclose = component.find("lookup-pill");
                $A.util.addClass(forclose, 'slds-show');
                $A.util.removeClass(forclose, 'slds-hide');
                
                
                var forclose = component.find("searchRes");
                $A.util.addClass(forclose, 'slds-is-close');
                $A.util.removeClass(forclose, 'slds-is-open');
                
                var lookUpTarget = component.find("lookupField");
                $A.util.addClass(lookUpTarget, 'slds-hide');
                $A.util.removeClass(lookUpTarget, 'slds-show');  
            }
        
    },
    // automatically call when the component is done waiting for a response to a server request.  
    hideSpinner : function (component, event, helper) {
        var spinner = component.find('spinner');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : false });
        evt.fire();    
    },
    // automatically call when the component is waiting for a response to a server request.
    showSpinner : function (component, event, helper) {
        var spinner = component.find('spinner');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : true });
        evt.fire();    
    },
})