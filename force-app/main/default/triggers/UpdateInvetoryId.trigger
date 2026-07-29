trigger UpdateInvetoryId on Reject_Analysis__c (before insert) 
{
	List<Reject_Analysis__c> rejectsList = New List<Reject_Analysis__c>();
    
    For(Reject_Analysis__c rejs: Trigger.New)
    {
		if(rejs.Inventory__c == null)
		{
			rejectsList.add(rejs);
		}
        
    }
    
    if(!rejectsList.isEmpty())
    {
        UpdateRejectAnalysisInventory.appendRejectInv(rejectsList);
    }
    
}