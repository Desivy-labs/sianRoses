({
	helperMethod : function() {
		
	},
    uploadHelper: function(component, event,documentId) {
        
        var action = component.get('c.populateForecastFromCSV');
        action.setParams({"documentId":documentId});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                component.set("v.forecastSpinner",false);
                var rows = response.getReturnValue();
                console.log(JSON.stringify(rows))
                for(var x in rows)
                {
                    component.set("v.forecastRecordtitle",rows[x]['title']);
                    component.set("v.forecastRecords",rows[x]['body']);
                }
            }
            else if (state === "ERROR") 
            {
                component.set("v.forecastSpinner",false);
                var errors = response.getError();
                if(Array.isArray(errors)){
                    this.alertActionStatus(errors[0].exceptionType,errors[0].message,"error")
                }
                console.log(errors);
                
            }
        }));
        $A.enqueueAction(action);
        
    },
    
    upsertForecastVolume : function(component, event)
    {
        var fv=component.get("v.forecastVolume");
        console.log(JSON.stringify(fv))
        var recordId=component.get("v.objectId");
        var action = component.get('c.createForecastVolume');
        action.setParams({"forecastVolum":fv});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                if (rows && rows.Id) {
                    component.set("v.myRecordId",rows.Id);
                    component.set("v.upsertedForecastVol",rows);
                    component.set("v.readyForUpload", true);
                    console.log(rows);
                } else {
                    this.alertActionStatus("Initialization Error", "Could not verify forecast header record.", "error");
                }
            }
            else if (state === "ERROR") 
            {
                var errors = response.getError();
                var message = "An error occurred while preparing the forecast volume.";
                if (errors && errors[0] && errors[0].message) {
                    message = errors[0].message;
                }
                this.alertActionStatus("Initialization Error", message, "error");
            }
        }));
        $A.enqueueAction(action);
    },
    upsertForecast : function(component, event)
    {
        var variety = component.get("v.varietyName");
        var forecastWeek = component.get('v.forecastVolume.Week__c');
        var records = component.get("v.forecastRecords");
        var title = component.get("v.forecastRecordtitle");
        var action = component.get('c.upsertForecast');
        var forecastVol =  component.get("v.upsertedForecastVol");
        action.setParams({"forecastRecord":JSON.stringify(records),"titleRecords":JSON.stringify(title),'ForecastVol':forecastVol,'Week':forecastWeek});
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") 
            {
                var rows = response.getReturnValue();
                this.alertActionStatus("Forecast upload","Forecast has been uploaded successfully","success")
              component.set("v.forecastSpinner",false);
                console.log(rows)
            }
            else if (state === "ERROR") 
            {
                component.set("v.forecastSpinner",false);
                let message = 'Unknown error'; // Default error message
                var errors = response.getError();
                 if (errors && Array.isArray(errors) && errors.length > 0) {
                    for (var i = 0; i < errors.length; i++) { 
                        message = message +'Error'+ i + ':' + errors[i].message;
                    }
                }
                this.alertActionStatus("Error","Error : "+message,"error");
            }
         }));
        $A.enqueueAction(action);
    },
    getWeek : function (enteredDate)
    {
       
        var capturedDate = new Date(enteredDate)
            var jan4th = new Date(capturedDate.getFullYear(),0,4);
        	console.log(jan4th)
           return Math.ceil((((capturedDate - jan4th) / 86400000) + jan4th.getDay()+1)/7);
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
    getFirstMondayOfWeek : function(weekNo)
    {
        var firstMonday = new Date(new Date().getFullYear(), 0, 4, 0, 0, 0, 0);
        while (firstMonday.getDay() != 1) {
            firstMonday.setDate(firstMonday.getDate() - 1);
        }
        if (1 <= weekNo && weekNo <= 52)
            return firstMonday.setDate(firstMonday.getDate() + 7 * (weekNo - 1));
        
        firstMonday.setDate(firstMonday.getDate() + 7 * (weekNo - 1));
        if (weekNo == 53 && firstMonday.getDate() >= 22 && firstMonday.getDate() <= 28)
            return firstMonday;
        
        return null;
 
    },
})