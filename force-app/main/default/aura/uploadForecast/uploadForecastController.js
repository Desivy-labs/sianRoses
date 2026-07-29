({
  
	myAction : function(component, event, helper) {
		
	},
    saveForecastVolume : function(component, event, helper) {
        component.set('v.forecastVolume.Observation_Date__c',new Date(helper.getFirstMondayOfWeek(component.get('v.forecastVolume.Week__c'))));
        helper.upsertForecastVolume(component, event);
	},
    handleUploadFinished: function (component, event,helper) {
        
        var uploadedFiles = event.getParam("files");
        console.log(uploadedFiles);
        var documentId=[];
        for(var x in uploadedFiles)
        {
            documentId.push(uploadedFiles[x].documentId);
        }
        var obdate = new Date(component.get("v.observationdate"));
        /*var forecastVol=component.get("v.forecastVolume");
        forecastVol.Observation_Date__c = component.get("v.observationdate");
        forecastVol.Variety__c = component.get("v.varietyName");
        forecastVol.Unique_Identifier__c = component.get("v.varietyName")+'_'+helper.getWeek(component.get("v.observationdate"))+'_'+obdate.getFullYear();*/
        //component.set("v.forecastVolume",forecastVol);
        component.set("v.forecastSpinner",true);
        helper.uploadHelper(component, event,documentId);
       
       
    },
    inventoryLookupEvent : function (component, event,helper) {
        var evnt = event.getParam("searchString");
        console.log(evnt);
        var forecastrecrd=component.get("v.forecastRecords");
        if(evnt.hasOwnProperty('VarietyName'))
        {
            component.set("v.varietyName",evnt.VarietyName );
            component.set("v.objectId",evnt.inventoryId);
        }
        if(evnt.hasOwnProperty('recordIndex'))
        {
            forecastrecrd[evnt.recordIndex].Variety = evnt.VarietyName;
            component.set("v.forecastRecords",forecastrecrd);
        }
        
        var observationMonth=component.get("v.seletedmonth");
        
       
    },
    greenLookEvent : function (component, event,helper) {
        var evnt = event.getParam("searchString");
        var forecastrecrd=component.get("v.forecastRecords");
        if(evnt.hasOwnProperty('recordIndex'))
        {
            forecastrecrd[evnt.recordIndex].grnhouse = JSON.parse(JSON.stringify(evnt));
            component.set("v.forecastRecords",forecastrecrd);
        }
    },
    flowerVaietyLookEvent :function (component, event,helper)
    {
        var evnt = event.getParam("searchString");
        var forecastrecrd=component.get("v.forecastRecords");
        if(evnt)
        {
            if(evnt.hasOwnProperty('recordIndex'))
            {
                forecastrecrd[evnt.recordIndex][0].flower=JSON.parse(JSON.stringify(evnt));
                component.set("v.forecastRecords",forecastrecrd);
                console.log(forecastrecrd[evnt.recordIndex])
                console.log(component.get("v.forecastRecords"))
            }
        }
        
        
    },
    updateVolume : function (component, event,helper) 
    {
        var forecastrecrds=component.get("v.forecastRecords");
        var forecastRcord=event.getSource().get("v.labelClass");
         var len35 = forecastRcord.length35 != '' ? forecastRcord.length35 : 0;
        var len40 = forecastRcord.length40 != '' ? forecastRcord.length40 : 0
        var len50 = forecastRcord.length50 != '' ? forecastRcord.length50 : 0
        var len60 = forecastRcord.length60 != '' ? forecastRcord.length60 : 0
        var len70 = forecastRcord.length70 != '' ? forecastRcord.length70 : 0
        var len80 = forecastRcord.length80 != '' ? forecastRcord.length80 : 0
        var len90 = forecastRcord.length90 != '' ? forecastRcord.length90 : 0
        forecastRcord.volume = parseInt(len35) + parseInt(len40) + parseInt(len50) + parseInt(len60) + parseInt(len70) + parseInt(len80) + parseInt(len90);
        
        component.set("v.forecastRecords",forecastrecrds);
        console.log(forecastRcord)
    },
    changeMonthValue : function (component, event,helper) 
    {
        
        var objectId=component.get("v.objectId");
        if(objectId!='')
        {
            //component.set("v.myRecordId",objectId);
        }
        
    },
    saveForecast : function(component, event,helper)
    {
        /*var observationDate = component.find('obsdate')
        var dateIsBlank = false
        var greenhouse = component.find("grnhse");
        
        for(var d in observationDate)
        {
            observationDate[d].get("v.value");
            if(observationDate[d].get("v.value")=='')
            {
                dateIsBlank = true;
            }
        }
        if(dateIsBlank)
        {
            helper.alertActionStatus("Date is Blank","Observation date is blank. Kindly fill it in","error");
        }
        else
        {*/
           
        //}
        var flowerIdBlank = false;
        var records = component.get("v.forecastRecords");
        for(var x in records)
        {
            
            if(records[x][0].hasOwnProperty('flower'))
            {
                if(!records[x][0].flower.hasOwnProperty('Id'))
                {
                    flowerIdBlank = true;
                } 
            }
            else
            {
                flowerIdBlank = true;
            }
            
        }
        if(flowerIdBlank)
        {
            helper.alertActionStatus("Flower Variety","Flower Variety is blank. Kindly fill it in","error");
        }
        else
        {
            component.set("v.forecastSpinner",true);
            helper.upsertForecast(component, event);
        }
         
        
    }
})