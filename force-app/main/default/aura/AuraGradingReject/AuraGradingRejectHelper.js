({
	helperMethod : function() {
		
	},
    getFieldDetails : function(component)
    {
        let action = component.get('c.getSObjectDetails');
        //action.setParams({"orderDetails":orderDetails});
        action.setCallback(this, $A.getCallback(function (response) {
            let state = response.getState();
            
            if (state === "SUCCESS") {     
                this.startMethod(component, 'fetchData-SUCCESS');
                let results = response.getReturnValue();
                
                component.set("v.fieldInfo",this.orderColumns(results, this.sortArray(), 'fieldAPIName'));
                this.log('results', this.sortArray());
                this.log('results', results)
                this.log('results', this.orderColumns(results, this.sortArray(), 'fieldAPIName'));
                
                this.stopMethod(component);
            }
            else if (state === "ERROR") {
                let errors = response.getError();
                console.log(errors)
                this.showNotificationMessage(true, "Error", "slds-theme_error", this.getErrMessage(errors) )
                this.showErrMessage(this.getErrMessage(errors));
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    orderColumns : function(array, orderArray, key) {
        array.sort( function (a, b) {
            var A = a[key], B = b[key];
            if (orderArray.indexOf(A) > orderArray.indexOf(B)) {
                return 1;
            } else {
                return -1;
            }
         
         });
    	return array;
    },
    sortArray : function(){
        return [
            'Reject_Date__c',
            'Damages__c',
            'Broken__c',
            'Opens__c',
            'Caterpillar__c',
            'PM_Neck__c',
            'DM__c',
            'Wilt__c',
            'Leaf_Burn__c',
            'Bot__c',
            'Aphid__c',
			'Bent_Weak__c',
			'Bud_Wood__c',
			'Bull_Head__c',
			'Excess__c',
			'Gifts__c',
			'Mite__c',
			'Offtype__c',
			'Peican__c',
			'PM__c',
			'PM_Dry__c',
			'PM_Fresh__c',
			'Short__c',
			'SM__c',
			'Thrip__c',
			'Thrip_Dam__c',
			'Vase_Life__c',
			'Wilt__c',
        ];
    },
    getlookupDetails: function(component,records, rejectDetails){
        this.log('records', records)
        let action = component.get('c.getLookupId');
        action.setParams({"filter":JSON.stringify(records)});
        action.setCallback(this, $A.getCallback(function (response) {
            let state = response.getState();
            component.set("v.loadingSpinner", false);
            if (state === "SUCCESS") {     
                this.startMethod(component, 'fetchData-SUCCESS');
                let results = response.getReturnValue();
                
                this.log('rejectDetails', rejectDetails);
                for(let g in results){
                    const result = rejectDetails.find(item => item.Flower_Variety__c === results[g]['variety'] && item.Greenhouse__c === records[g]['greenhouse']);
                    result.Greenhouse__c = results[g]['greehouseId'];
                    result['Type_of_Rejects__c'] = 'Grading Floor';
                    delete result.Flower_Variety__c;
                    this.log('results', result);
                }
                component.set('v.insertGradingRejects', rejectDetails);
                this.log('rejectDetails', rejectDetails);
                this.log('results', results);
                
                this.stopMethod(component);
            }
            else if (state === "ERROR") {
                let errors = response.getError();
                console.log(errors)
                this.showNotificationMessage(true, "Error", "slds-theme_error", this.getErrMessage(errors) )
                this.showErrMessage(this.getErrMessage(errors));
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    saveGradingRejects: function(component){
        let rejectRecords = component.get('v.insertGradingRejects');
        let action = component.get('c.createGradingRejects');
        action.setParams({"reject":JSON.stringify(rejectRecords)});
        action.setCallback(this, $A.getCallback(function (response) {
            let state = response.getState();
            component.set("v.loadingSpinner", false);
            if (state === "SUCCESS") {     
                this.startMethod(component, 'fetchData-SUCCESS');
                let results = response.getReturnValue();
                this.log('results', results);
                this.showSuccessMessage('Grading rejects saved.');
                component.set("v.gradingRejects", []);
                this.stopMethod(component);
            }
            else if (state === "ERROR") {
                let errors = response.getError();
                console.log(errors)
                this.showNotificationMessage(true, "Error", "slds-theme_error", this.getErrMessage(errors) )
                this.showErrMessage(this.getErrMessage(errors));
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    downloadCSV : function(csv, filename) 
    {
        let csvFile;
        let downloadLink;
        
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
    updateCurrentTime : function(component) {
        let currentTime = new Date();
        currentTime = currentTime.toLocaleTimeString();
        component.set("v.getCurrentTime", currentTime);

        // Call the same function again after 1 second
        setTimeout(function() {
            this.updateCurrentTime(component);
        }.bind(this), 1000);
    },
    show: function (cmp, event) {
        component.set("v.loadingSpinner", true);
    },
    hide:function (cmp, event) {
        component.set("v.loadingSpinner", false);
    },
    decodeBase64: function(s) {
        return atob(s);
    },
    encode_utf8 : function(s) {
      return unescape(encodeURIComponent(s));
    },
    decode_utf8 : function(s) {
      return decodeURIComponent(escape(s));
    },
    showNotificationMessage : function(showMsg, msgTitle, themeStyle, message ){
        component.set("v.showMessage",showMsg);//true/false
        component.set("v.MessageTitle", msgTitle);
        component.set("v.messageTheme", themeStyle);//slds-theme_success, slds-theme_error
        component.set("v.errorMessage", message);
    },
    
    startMethod: function (cmp, name) {
        if (this['isDebugLog']) {
            console.group('%s, time: %f', name, new Date().getTime());
        }
    },

    stopMethod: function (cmp) {
        if (this['isDebugLog']) {
            console.groupEnd();
        }
    }, 
    
    log: function (label, values, style) {
        if (this['isDebugLog']) {
            style = style || '';
            if (!values) {
                values = label;
                label = '';
            }
            if (Array.isArray(values)) {
                if (label) {
                    console.log('%c' + label, style);
                }
                console.log(values);
            } else if (typeof values === 'object') {
                if (label) {
                    console.log('%c' + label, style);
                }
                console.log(JSON.parse(JSON.stringify(values)));
            } else {
                if (label) {
                    console.log('%c' + label + ' - ' + values, style);
                } else {
                    console.log(values);
                }
            }
        }
    },
    
    getErrMessage: function (errors) {
        this.log('getErrMessage');
        let message = 'Unknown error';
        if (errors && Array.isArray(errors) && errors.length > 0) {
            let msgErrors = '';
            errors.forEach(function (err) {
                if (err.hasOwnProperty('message')) {
                    msgErrors += err.message + '\n';
                }
                if (err.hasOwnProperty('pageErrors')) {
                    if (Array.isArray(err.pageErrors) && err.pageErrors.length > 0) {
                        err.pageErrors.forEach(function (pageErrors) {
                            if (pageErrors.hasOwnProperty('message')) {
                                msgErrors += pageErrors.message + '\n';
                            }
                        });
                    }
                }
                if (err.hasOwnProperty('fieldErrors')) {
                    if (Array.isArray(err.fieldErrors) && err.fieldErrors.length > 0) {
                        err.fieldErrors.forEach(function (fieldErrors) {
                            if (fieldErrors.hasOwnProperty('message')) {
                                msgErrors += fieldErrors.message + '\n';
                            }
                        });
                    }
                }
            });
            if (msgErrors) {
                message = msgErrors;
            }
        }
        return message;
    },
    
    showErrMessage: function (message, title) {
        this.log('showErrMessage');
        this.showMessage(title, message, 'error', 10000);
    },

    showSuccessMessage: function (message, title) {
        this.log('showSuccessMessage');
        this.showMessage(title, message, 'success');
    },

    showWarningMessage: function (message, title) {
        this.log('showWarningMessage');
        this.showMessage(title, message, 'warning');
    },

    showMessage: function (title, message, type, duration, mode) {
        this.log('showMessage');
        duration = duration || (type === 'error') ? 6000 : 3000;
        mode = mode || 'disptable';
        switch (type) {
            case 'error':
                console.error(message);
                break;
            case 'warning':
                console.warn(message);
                break;
            default:
                console.log(type + ' ' + message);
        }
        let toast = $A.get('e.force:showToast');
        if (toast !== undefined) {
            toast.setParams({
                'title': title,
                'message': message,
                'type': type,
                'mode': mode,
                'duration': duration
            });
            toast.fire();
        }
        else {
            alert(message);
        }
    },
    
    rejectDetailsInfo : function(component){
        let gradingRejects = component.get("v.gradingRejects");
        let rejectRecords = [];
    	this.log('gradingRejects', gradingRejects);
        gradingRejects.forEach((record,index) => {
            console.log(record);
            let fiedObj = {};
            for(let r in record){
            	fiedObj[record[r]['fieldAPIName']] = record[r]['fieldValue'];
        	}
            rejectRecords.push(fiedObj);
        });
        return rejectRecords;
    }
                
})