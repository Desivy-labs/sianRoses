trigger DeleteOrderProductTrigger on OpportunityLineItem (before delete) {
    
    list<OpportunityLineItem> opplnitms = new list<OpportunityLineItem>();
    if(Trigger.isDelete)
    {
        for(OpportunityLineItem opplnitm:Trigger.Old)
        {
            opplnitms.add(opplnitm);
        }
    }
	if(!opplnitms.isEmpty())
    {
        DeleteOrderProductFromOppProduct.getOpplineItems(opplnitms);
    }
}