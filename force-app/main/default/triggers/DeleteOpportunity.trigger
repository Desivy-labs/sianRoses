trigger DeleteOpportunity on Opportunity (before delete) {
    
    list<Opportunity> oppdelet = new list<Opportunity>();
    if(Trigger.isDelete)
    {
        for(Opportunity opp:Trigger.Old)
        {
            oppdelet.add(opp);
        }
    }
    if(!oppdelet.isEmpty())
    {
       DeleteOpportunityController.getOpportunity(oppdelet);
    }

}