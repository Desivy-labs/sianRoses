trigger OpportunityConsignmentNumber on Opportunity (before insert,before update) {
    
    list<Opportunity> Opportunities = new list<Opportunity>();
    list<Opportunity> OpportunityFreights = new list<Opportunity>();
    if(checkRecursion.runOnce())
    {
        if(Trigger.isInsert || Trigger.isUpdate)
        {
            for(Opportunity opp: Trigger.New)
            {
                System.debug('==================================================>'+opp.Consignment_Number__c);
                if(opp.Consignment_Number__c==null && opp.StageName=='Ready for order')
                {
                    Opportunities.add(opp);
                }               
            }
        }
       
    }
    if(Trigger.isUpdate)
    {
        for(Opportunity opp: Trigger.New)
        {
            if(opp.Account_Freight__c == null )
            {
                OpportunityFreights.add(opp);
            }
        }
    }
    
    if(!Opportunities.isEmpty())
    {
        OpportunityConsigmentController.getOpportunityRecords(Opportunities);
    }
    if(!OpportunityFreights.isEmpty())
    {
        OpportunityConsigmentController.getOpportunities(OpportunityFreights);
    }

}