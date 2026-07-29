({
	myAction : function(component, event, helper) {
		
	},
    existingRecords : function(component, event, helper) 
    {
        var existingRecord=component.get("v.existingRecord");
        //console.log(JSON.stringify(existingRecord))
        if(existingRecord)
        {
            if(existingRecord.hasOwnProperty("Id"))
            {
                //console.log(JSON.stringify(existingRecord))
                component.set("v.selectedRecord",existingRecord);
                var forclose = component.find("lookup-pill");
                $A.util.addClass(forclose, 'slds-show');
                $A.util.removeClass(forclose, 'slds-hide');
                
                
                var forclose = component.find("searchRes");
                $A.util.addClass(forclose, 'slds-is-close');
                $A.util.removeClass(forclose, 'slds-is-open');
                
                var lookUpTarget = component.find("lookupField");
                $A.util.addClass(lookUpTarget, 'slds-hide');
                $A.util.removeClass(lookUpTarget, 'slds-show');
                //helper.fetchExistingRecords(component, event);
            }
            else
            {
                helper.fetchExistRecord(component, event)
            }
        }
        else
        {
            var name = component.get("v.searchName");
            if(name)
            {
            	helper.fetchExistRecord(component, event);
            }
        }
    },
    selectedOption : function(component, event, helper)
    {      
        var index=event.currentTarget.getAttribute('data-Index');
        // call the event  
        var selectedOpt = component.get("v.listOfSearchRecords")[index];
        if(selectedOpt)
        {
             component.set("v.selectedRecord" , selectedOpt); 
            var compEvent = component.getEvent("customLookup");
            compEvent.setParams({"searchString" : component.get("v.listOfSearchRecords")[index],"recordIndex" : component.get("v.recordIndex") });  
            // fire the event  
            compEvent.fire();
            var forclose = component.find("lookup-pill");
            $A.util.addClass(forclose, 'slds-show');
            $A.util.removeClass(forclose, 'slds-hide');
            
            
            var forclose = component.find("searchRes");
            $A.util.addClass(forclose, 'slds-is-close');
            $A.util.removeClass(forclose, 'slds-is-open');
            
            var lookUpTarget = component.find("lookupField");
            $A.util.addClass(lookUpTarget, 'slds-hide');
            $A.util.removeClass(lookUpTarget, 'slds-show'); 
            component.set("v.openProductModal", false);
           //component.set("v.SearchKeyWord",component.get("v.listOfSearchRecords")[index])
        }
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
        component.set("v.selectedRecord", {'Name':'','Id':''} ); 
        var varietyType = component.get("v.additionalFilter2")
        var compEvent = component.getEvent("customLookup");
        var labelName = component.get("v.labelName");
        compEvent.setParams({"searchString" : {'cleared':true,"Family":varietyType},"recordIndex" : component.get("v.recordIndex")});  
        // fire the event  
        compEvent.fire();
    },
    
  // This function call when the end User Select any record from the result list.   
    handleComponentEvent : function(component, event, helper) {
    // get the selected Account record from the COMPONETN event 	 
       var selectedEvent = event.getParam("searchString");
       if(selectedEvent!=null)
       {
           component.set("v.selectedRecord" , selectedEvent); 
           if(!selectedEvent.hasOwnProperty('label'))
           {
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
       }
        
      
	},
  // automatically call when the component is done waiting for a response to a server request.  
    hideSpinner : function (component, event, helper) {
        if(component.get("v.openProductModal"))
        {
            var spinner = component.find('spinner');
            var evt = spinner.get("e.toggle");
            evt.setParams({ isVisible : false });
            evt.fire(); 
        }
    },
 // automatically call when the component is waiting for a response to a server request.
    showSpinner : function (component, event, helper) {
        if(component.get("v.openProductModal"))
        {
            var spinner = component.find('spinner');
            var evt = spinner.get("e.toggle");
            evt.setParams({ isVisible : true });
            evt.fire();  
        }
    },
    handleKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if(component.find('enter-search'))
        {
            var queryTerm = component.find('enter-search').get('v.value');
            if (isEnterKey) 
            {
                if(queryTerm)
                {
                    component.set("v.openProductModal",true);
                    component.set('v.issearching', true);
                    var forOpen = component.find("searchRes");
                    $A.util.addClass(forOpen, 'slds-is-open');
                    $A.util.removeClass(forOpen, 'slds-is-close');
                    helper.searchHelper(component,event,queryTerm);
                }
                else
                {
                    component.set("v.openProductModal",false);
                    component.set("v.listOfSearchRecords", null ); 
                    var forclose = component.find("searchRes");
                    $A.util.addClass(forclose, 'slds-is-close');
                    $A.util.removeClass(forclose, 'slds-is-open');
                }
            }
            else
            {
                if(queryTerm)
                {
                    component.set("v.openProductModal",true);
                    component.set('v.issearching', true);
                    var forOpen = component.find("searchRes");
                    $A.util.addClass(forOpen, 'slds-is-open');
                    $A.util.removeClass(forOpen, 'slds-is-close');
                    helper.searchHelper(component,event,queryTerm);
                }
                else
                {
                    component.set("v.openProductModal",false);
                    component.set("v.listOfSearchRecords", null ); 
                    var forclose = component.find("searchRes");
                    $A.util.addClass(forclose, 'slds-is-close');
                    $A.util.removeClass(forclose, 'slds-is-open');
                }
            }
        }
    },
    enteredProduct : function(component, event, helper)
    {
         var isEnterKey = event.keyCode === 13;
        var searchProd = event.getSource().get("v.value");
        if (isEnterKey) 
        {
            if(searchProd)
            {
                component.set('v.issearching', true);
                var forOpen = component.find("searchRes");
                $A.util.addClass(forOpen, 'slds-is-open');
                $A.util.removeClass(forOpen, 'slds-is-close');
                helper.searchHelper(component,event,searchProd);
            }
            else
            {
                component.set("v.listOfSearchRecords", null ); 
                var forclose = component.find("searchRes");
                $A.util.addClass(forclose, 'slds-is-close');
                $A.util.removeClass(forclose, 'slds-is-open');
            }
        }
        else
        {
            if(searchProd)
            {
                component.set('v.issearching', true);
                var forOpen = component.find("searchRes");
                $A.util.addClass(forOpen, 'slds-is-open');
                $A.util.removeClass(forOpen, 'slds-is-close');
                helper.searchHelper(component,event,searchProd);
            }
            else
            {
                component.set("v.listOfSearchRecords", null ); 
                var forclose = component.find("searchRes");
                $A.util.addClass(forclose, 'slds-is-close');
                $A.util.removeClass(forclose, 'slds-is-open');
            }
        }
        
    },
    openModel: function(component, event, helper) {
        // Set isModalOpen attribute to true
        component.set("v.openProductModal", true);
    },
    
    closeModel: function(component, event, helper) {
        // Set isModalOpen attribute to false  
        component.set("v.openProductModal", false);
    },
    submitDetails: function(component, event, helper) {
      // Set isModalOpen attribute to false
      //Add your code to call apex method or do some processing
      component.set("v.openProductModal", true);
   },
})