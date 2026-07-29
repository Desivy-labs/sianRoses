({
	doInit : function(component, event, helper) {
        helper['isDebugLog'] = component.get('v.isDebugLog');
		helper.startMethod(component, 'doInit');
        helper.getFieldDetails(component);
        helper.updateCurrentTime(component);
        helper.stopMethod(component);
	},
    exportTableToCSV : function(component, event, helper) {
        let csv = [];
        var rows = document.querySelectorAll("table#gradingReject tr");
        
        for (let i = 0; i < rows.length; i++) {
            let row = [], cols = rows[i].querySelectorAll("td, th");
            
            for (let j = 0; j < cols.length; j++) 
                row.push(cols[j].innerText);
            
            csv.push(row.join(","));        
        }
        
        // Download CSV file
        helper.downloadCSV(csv.join("\n"), 'Grading_Reject_Template.csv');
    },
    handleFilesChange : function(component,event,helper)
    {
        component.set("v.loadingSpinner", true);
        let files = component.get("v.uploadGradingReject");
        if (files && files.length > 0) {
            let file = files[0][0];
            console
            let reader = new FileReader();
            reader.onloadend = function() 
            {
                let dataURL = reader.result;
                //let dataURL = readAsText(reader, "UTF-8");
                let content = dataURL.match(/,(.*)$/)[1];
                let records = helper.decodeBase64(content).split(/\r\n|\n/);
                //let records = helper.decode_utf8(content).split(/\r\n|\n/);
                helper.log('results', records);
                let rejectRecords = [];
                let fieldInfo = component.get("v.fieldInfo");
                let columnRecords = records[0].split(",");
                let columns = [];
                for(let c in columnRecords){
                    columns.push(columnRecords[c].replace('ï»¿', ''));
                }
                helper.log('columns-results', columns);
                
                for(let x in records)
                { 
                    if(x>0)
                    {
                        helper.log('columns-results', columns);
                        if(records[x] && records[x].split(",")[1].length>0)
                        {
                            let fieldDetails = [];
                            let result = fieldInfo.find((item, index) => {
                                let fieldObject = {};
                                let index2 = columns.indexOf(item.fieldName);
                                if(columns.includes(item.fieldName) && index === index2){
                                    fieldObject['fieldAPIName'] = fieldInfo[index]['fieldAPIName'];
                                    fieldObject['fieldName'] = fieldInfo[index]['fieldName'];
                                    fieldObject['fieldType'] = fieldInfo[index]['fieldType'];
                                    fieldObject['fieldValue'] = records[x].split(",")[index2].trim();
                                    fieldDetails.push(fieldObject);
                                }
                            });
                            console.log('resultDetails2', fieldDetails);
                            /*let reject = {};
                            reject['Flower_Variety__c'] = records[x].split(",")[0].trim();
                            reject['Greenhouse__c'] = records[x].split(",")[1].trim();
                            reject['Aphid__c'] = records[x].split(",")[2].trim() ? records[x].split(",")[2].trim():null ;
                            reject['Bent_Weak__c'] = records[x].split(",")[3].trim() ? records[x].split(",")[3].trim():null ;
                            reject['Bot__c'] = records[x].split(",")[4].trim() ? records[x].split(",")[4].trim() : null;
                            reject['Broken__c'] = records[x].split(",")[5].trim() ? records[x].split(",")[5] : null;
                            reject['Bud_Wood__c'] = records[x].split(",")[6].trim() ? records[x].split(",")[6] : null;
                            reject['Bull_Head__c'] = records[x].split(",")[7];
                            reject['Caterpillar__c'] = records[x].split(",")[8];
                            reject['Damages__c'] = records[x].split(",")[9];
                            reject['DM__c'] = records[x].split(",")[10];
                            reject['Excess__c'] = records[x].split(",")[11];
                            reject['Gifts__c'] = records[x].split(",")[12];
                            reject['Leaf_Burn__c'] = records[x].split(",")[13];
                            reject['Local_Sales__c'] = records[x].split(",")[14];
                            reject['Mite__c'] = records[x].split(",")[15];
                            reject['Offtype__c'] = records[x].split(",")[16];
                            reject['Opens__c'] = records[x].split(",")[17];
                            reject['Peican__c'] = records[x].split(",")[18];
                            reject['PM__c'] = records[x].split(",")[19];
                            reject['PM_Dry__c'] = records[x].split(",")[20];
                            reject['PM_Fresh__c'] = records[x].split(",")[21];
                            reject['PM_Neck__c'] = records[x].split(",")[22];
                            reject['Short__c'] = records[x].split(",")[23];
                            reject['SM__c'] = records[x].split(",")[24];
                            reject['Thrip__c'] = records[x].split(",")[25];
                            reject['Thrip_Dam__c'] = records[x].split(",")[26];
                            reject['Vase_Life__c'] = records[x].split(",")[27];
                            reject['Wilt__c'] = records[x].split(",")[28];
                            productRecords.push(reject);
                            console.log(JSON.stringify(reject))*/
                            rejectRecords.push(fieldDetails);
                        }   
                    }
                }
                component.set("v.gradingRejects", rejectRecords); 
            	helper.log('columns', component.get("v.gradingRejects"));
            	let rejectDetails = helper.rejectDetailsInfo(component);
            	let greenhouses = [];
                for(let r in rejectDetails){
                    let greenhousesObj = {};
                    greenhousesObj['variety'] = rejectDetails[r].Flower_Variety__c;
                    greenhousesObj['greenhouse'] = rejectDetails[r].Greenhouse__c;
                    greenhouses.push(greenhousesObj);
                }
                helper.getlookupDetails(component, greenhouses, rejectDetails);
                //component.set("v.productRecord",productRecords);
               
            }
            reader.readAsDataURL(file);
        }
        else{
            helper.hide(component,event);
        }
    },
    submitRejects : function(component,event,helper) {
    	let rejectRecords = component.get('v.insertGradingRejects');
    	let errorMessages = [];
        for(var x in rejectRecords){
            if(rejectRecords[x].hasOwnProperty('Greenhouse__c')){
                if(rejectRecords[x]['Greenhouse__c'] == null){
                    errorMessages.push('Please ensure you have captured the correct greenhouse');
                }
            }
        }
    	const errorMessage = [...new Set(errorMessages)];
        if(errorMessages.length > 0){
            helper.showNotificationMessage(true, "Error", "slds-theme_error", errorMessage[0] )
            helper.showErrMessage(this.getErrMessage(errorMessage[0]));
        } else {
            component.set("v.loadingSpinner", true);
            helper.saveGradingRejects(component);
        }
    	
    }
})