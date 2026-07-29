({
	myAction : function(component, event, helper) {
		
	},
    existingGreenhouse : function(component, event, helper) {
       
        if(component.get("v.existingGreenhouseRecord") !=null)
        {
            var compEvent = component.getEvent("lookupGreenhouse");
            compEvent.setParams({"searchString" : component.get("v.existingGreenhouseRecord") });  
            // fire the event  
            compEvent.fire();
        }
        //helper.existingGreen(component, event);
	},
    selectGreenHouse : function(component, event, helper)
    {      
        var index=event.currentTarget.getAttribute('data-Index');
        // call the event  
        var greenhouseObject = {};
        var ghRecord=component.get("v.listOfSearchRecords")[index];
        for(var x in ghRecord)
        {
            greenhouseObject[x] = ghRecord[x];
        }
        greenhouseObject['recordIndex'] = component.get("v.recordIndex");
        var compEvent = component.getEvent("lookupGreenhouse");
        compEvent.setParams({"searchString" : greenhouseObject });  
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
        var greenhouseObject = {};
        greenhouseObject['recordIndex'] = component.get("v.recordIndex");
        var compEvent = component.getEvent("lookupGreenhouse");
        compEvent.setParams({"searchString" : greenhouseObject });  
        // fire the event  
        compEvent.fire();
    },
    
  // This function call when the end User Select any record from the result list.   
    handleComponentEvent : function(component, event, helper) {
        
    // get the selected Account record from the COMPONETN event 	 
       var selectedGreenhouseGetFromEvent = event.getParam("searchString");
        if(selectedGreenhouseGetFromEvent.hasOwnProperty('Id'))
        {
            component.set("v.selectedRecord" , selectedGreenhouseGetFromEvent); 
            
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