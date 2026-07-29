global class batchCreateScheduledOpportunity implements Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        String query = 'SELECT Id, Schedule__c,Name,AccountId,Type, Approval_Status__c,Schedule_Start_Date__c,Schedule_End_Date__c,Scheduled__c, Lastcreateddayschedule__c, Pricebook2Id,CurrencyIsoCode,NextScheduledDate__c,createddate FROM Opportunity where Schedule__c !=null AND Account.Active__c=true and Schedule_End_Date__c > TODAY';
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Opportunity> scope)
    {
         
        convertCronJobExpression(scope);
    }
    global void finish(Database.BatchableContext BC)  
    {
        //system.scheduleBatch(New batchCreateScheduledOpportunity(),'Batch Schedule creating opportunity - ' + DateTime.now().getTime(),2); 
    }
    global list<date> convertCronJobExpression(list<Opportunity> opportunities)
    {
        list<Opportunity> updateOpportunity = new list<Opportunity>();
        map<Date, list<Opportunity>> mapDateOpportunities = new map<Date, list<Opportunity>>();
        list<date> scheduledDatelist = new list<date>();
        for(Opportunity opp:opportunities)
        {
            //system.debug('==============================='+opp.Schedule__c);
            //system.debug('==============================='+opp.Id);
            integer x;
            string cronExpression = opp.Schedule__c;
            String dateExpression ='';
            string Lastcreateddayschedule = opp.Lastcreateddayschedule__c;
            Date nextSchedule = opp.NextScheduledDate__c;
            list<String> listOfDays= new list<String>();
            for(x=0; x<cronExpression.split(' ').size(); x++)
            {
                
                String expression=cronExpression.split(' ')[x];
                string Day_of_month;
                string Month;
                String Day_of_week;
                String Year;
                integer range;
                integer v=1;
                Integer lastDayOfMonth= integer.valueOf(system.today().addMonths(1).toStartofMonth().addDays(-1).day());
                Integer nextSevendays=integer.valueof(system.today().day()) + 7;
                Integer nextSevenWeekdays=integer.valueof(system.today().day()) + 9;
                if(x==3)
                {
                    
                    if(expression.contains('*'))
                    {
                        system.debug('=================================>'+expression);
                        if(nextSchedule==null)
                        {
                            for(range=integer.valueof(system.today().day()); range<nextSevendays; range++)
                            {
                                
                                listOfDays.add(string.valueof(system.today().addDays(v).day()));
                                system.debug('=================================>'+listOfDays);
                                v++;
                            }
                        }
                        else
                        {
                            if(nextSchedule == system.today())
                            {
                                for(range=integer.valueof(Lastcreateddayschedule); range<integer.valueof(Lastcreateddayschedule)+7; range++)
                                {
                                    /*if(range == integer.valueof(system.today().day()))
                                    {
                                    listOfDays.add(string.valueof(system.today().day()));
                                    }
                                    else
                                    {*/
                                    integer b=integer.valueof(Lastcreateddayschedule)+v;
                                    listOfDays.add(string.valueof(system.today().addDays(v).day()));
                                     system.debug('=================================>'+listOfDays);
                                    v++;
                                    // }
                                }
                            }
                        }
                    }
                    else if(expression.contains('?'))
                    {
                        system.debug('=================================>'+expression);
                        string daysOfweek=cronExpression.split(' ')[5];
                        system.debug('=================================>'+cronExpression);
                        system.debug('=================================>'+daysOfweek);
                       
                        if(daysOfweek.contains(','))
                        {
                            if(nextSchedule==null)
                            {
                                for(range=integer.valueof(system.today().day()); range<nextSevenWeekdays; range++)
                                {
                                    if(range == integer.valueof(system.today().day()))
                                    {
                                        Date d = System.today();
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        for(String weekday: daysOfweek.split(','))
                                        {
                                            if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                            {
                                                listOfDays.add(string.valueof(system.today().day()));
                                               system.debug('=================================>'+listOfDays);
                                            }
                                        }
                                    }
                                    else
                                    {
                                        Date d = system.today().addDays(v);
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        for(String weekday: daysOfweek.split(','))
                                        {
                                            if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                            {
                                                system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+d.day());
                                                listOfDays.add(string.valueof(d.day()));
                                                system.debug('=================================>'+listOfDays);
                                                system.debug('VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV____everyday************ '+system.today().addDays(v));
                                            }
                                        }
                                        
                                        v++;
                                    }
                                    
                                }
                            }
                            else
                            {
                                if(nextSchedule == system.today())
                                {
                                    for(range=integer.valueof(Lastcreateddayschedule); range<integer.valueof(Lastcreateddayschedule)+7; range++)
                                    {
                                        if(range == integer.valueof(system.today().day()))
                                        {
                                            Date d = System.today();
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            for(String weekday: daysOfweek.split(','))
                                            {
                                                if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                                {
                                                    system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+string.valueof(system.today().day()));
                                                    listOfDays.add(string.valueof(system.today().day()));
                                                    system.debug('=================================>'+listOfDays);
                                                }
                                            }
                                        }
                                        else
                                        {
                                            Date d = system.today().addDays(v);
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            for(String weekday: daysOfweek.split(','))
                                            {
                                                if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                                {
                                                    system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+d.day());
                                                    listOfDays.add(string.valueof(d.day()));
                                                    system.debug('=================================>'+listOfDays);
                                                }
                                            }
                                            
                                            v++;
                                        }
                                        
                                    }
                                }
                                
                            }
                        }
                        else if(daysOfweek.contains('-'))
                        {
                            system.debug('=================================>'+daysOfweek);
                            system.debug('=================================>'+nextSchedule);
                            list<String> daysList=new list<String>{'MON','TUE','WED', 'THU','FRI'};    
                            if(nextSchedule==null)
                            {
                                for(range=integer.valueof(system.today().day()); range<=nextSevenWeekdays; range++)
                                {
                                    if(range == integer.valueof(system.today().day()))
                                    {
                                        Date d = System.today();
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        for(String weekday: daysList)
                                        {
                                            if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                            {
                                                system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+string.valueof(system.today().day()));
                                                listOfDays.add(string.valueof(system.today().day()));
                                                system.debug('=================================>'+listOfDays);
                                            }
                                        }
                                    }
                                    else
                                    {
                                        Date d = system.today().addDays(v);
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        for(String weekday: daysList)
                                        {
                                            if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                            {
                                                system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+d.day());
                                                listOfDays.add(string.valueof(d.day()));
                                                system.debug('=================================>'+listOfDays);
                                               
                                            }
                                        }
                                        
                                        v++;
                                    }
                                    
                                }
                            }
                            else
                            {
                                system.debug('=================================>'+daysOfweek);
                                if(nextSchedule == system.today())
                                {
                                    for(range=integer.valueof(Lastcreateddayschedule); range<=integer.valueof(Lastcreateddayschedule)+7; range++)
                                    {
                                        if(range == integer.valueof(system.today().day()))
                                        {
                                            Date d = System.today();
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            for(String weekday: daysList)
                                            {
                                                if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                                {
                                                    system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+string.valueof(system.today().day()));
                                                    listOfDays.add(string.valueof(system.today().day()));
                                                    system.debug('=================================>'+listOfDays);
                                                }
                                            }
                                        }
                                        else
                                        {
                                            Date d = system.today().addDays(v);
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            for(String weekday: daysList)
                                            {
                                                if(currentdayOfWeek.toUpperCase('KE').contains(weekday))
                                                {
                                                    system.debug('FFFFFFFFFFFFFFFFFFFFFFFF'+d.day());
                                                    listOfDays.add(string.valueOf(d.day()));
                                                    system.debug('=================================>'+listOfDays);
                                                }
                                            }
                                            
                                            v++;
                                        }
                                        
                                    }
                                }
                            }
                        }
                        else if(daysOfweek.contains('#'))
                        {
                            String weekday=daysOfweek.split('#')[0];
                            Integer DOM=Integer.valueOf(daysOfweek.split('#')[1]);
                            Date d = System.today();
                            Datetime dt = (DateTime)d;
                            String currentdayOfWeek = dt.format('EEEE');
                            if(currentdayOfWeek.toUpperCase('KE').contains(weekday) && DOM == currentWeekOfMonth(system.today()))
                            {
                                listOfDays.add(string.valueof(system.today().addDays(1).day())); 
                                system.debug('=================================>'+listOfDays);
                            }
                         }
                        else
                        {
                             system.debug('=================================>'+daysOfweek);
                            if(nextSchedule==null)
                            {
                                for(range=integer.valueof(system.today().day()); range<nextSevenWeekdays; range++)
                                {
                                    if(range == integer.valueof(system.today().day()))
                                    {
                                        Date d = Date.newInstance(System.today().year(), System.today().month(), range);
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        integer.valueof(system.today().day());
                                        if(currentdayOfWeek.toUpperCase('KE').contains(daysOfweek))
                                        {
                                            listOfDays.add(string.valueof(d.addDays(1).day()));
                                            system.debug('=================================>'+listOfDays);
                                        }
                                    }
                                    
                                    else
                                    {
                                        //Date d = System.today().addDays(range);
                                        Date d = Date.newInstance(System.today().year(), System.today().month(), range);
                                        Datetime dt = (DateTime)d;
                                        String currentdayOfWeek = dt.format('EEEE');
                                        integer.valueof(system.today().day());
                                        
                                        if(currentdayOfWeek.toUpperCase('KE').contains(daysOfweek))
                                        {
                                            listOfDays.add(string.valueof(d.day()));
                                            system.debug('=================================>'+listOfDays);
                                        }
                                    }
                                    
                                }
                            }
                            else
                            {
                                 system.debug('=================================>'+daysOfweek);
                                if(nextSchedule == system.today())
                                {
                                    for(range=integer.valueof(Lastcreateddayschedule); range<integer.valueof(Lastcreateddayschedule)+7; range++)
                                    {
                                        if(range == integer.valueof(system.today().day()))
                                        {
                                            Date d = Date.newInstance(System.today().year(), System.today().month(), range);
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            integer.valueof(system.today().day());
                                            if(currentdayOfWeek.toUpperCase('KE').contains(daysOfweek))
                                            {
                                                listOfDays.add(string.valueof(d.addDays(1).day()));
                                                system.debug('=================================>'+listOfDays);
                                            }
                                        }
                                        else
                                        {
                                            Date d = Date.newInstance(System.today().year(), System.today().month(), range);
                                            Datetime dt = (DateTime)d;
                                            String currentdayOfWeek = dt.format('EEEE');
                                            integer.valueof(system.today().day());
                                            if(currentdayOfWeek.toUpperCase('KE').contains(daysOfweek))
                                            {
                                                listOfDays.add(string.valueof(d.day()));
                                                system.debug('=================================>'+listOfDays);
                                            }
                                        }
                                        
                                    }
                                }
                                
                            }
                            
                        }
                    }
                    else if(expression.contains('L'))
                    {
                        Day_of_month = String.valueOf(system.today().addMonths(1).toStartofMonth().addDays(-1).day());
                        listOfDays.add(Day_of_month);
                        system.debug('=================================>'+listOfDays);
                    }
                    else
                    {
                        listOfDays.add(expression);
                        system.debug('=================================>'+listOfDays);
                    }
                    
                }
                else if(x==4)
                {
                    system.debug('=================================>'+expression);
                    if(expression.contains('-'))
                    {
                        system.debug('=================================>'+expression);
                        if(integer.valueof(expression.split('-')[0])>=integer.valueof(system.today().month()) || integer.valueof(expression.split('-')[1])<=integer.valueof(system.today().month()))
                        {
                            system.debug('=================================>'+system.today().month());
                            Month = String.valueOf(system.today().month());
                        }
                        else
                        {
                            system.debug('=================================>'+system.today().month());
                            Month = String.valueOf(system.today().month());
                        }
                    }
                    else
                    {
                        Month = expression;
                    }
                    dateExpression +=Month+',';
                }
                else if(x==6)
                {
                    if(expression.contains('-'))
                    {
                        if(integer.valueof(expression.split('-')[0])>=integer.valueof(system.today().year()) || integer.valueof(expression.split('-')[1])<=integer.valueof(system.today().year()))
                        {
                            Year = String.valueOf(system.today().year());
                        }
                    }
                    else
                    {
                        Year = expression;
                    }
                    dateExpression +=Year;
                    
                }
            }
            integer lastDay;
            Date nextScheduleDate;
            
            string expressionUpdate;
            system.debug('Days=====================================================>'+listOfDays);
            for(string days: listOfDays)
            {
                Date scheduleDate = Date.newInstance(integer.valueof(dateExpression.split(',')[1]),integer.valueof(dateExpression.split(',')[0]),integer.valueof(days));
                if(mapDateOpportunities.get(scheduleDate)==null)
                {
                    mapDateOpportunities.put(scheduleDate, new list<Opportunity>());
                }
                mapDateOpportunities.get(scheduleDate).add(opp);
                scheduledDatelist.add(Date.newInstance(integer.valueof(dateExpression.split(',')[1]),integer.valueof(dateExpression.split(',')[0]),integer.valueof(days)));
                lastDay = integer.valueof(days);
                system.debug('Days=====================================================>'+integer.valueof(dateExpression.split(',')[1]));
                system.debug('Days=====================================================>'+integer.valueof(dateExpression.split(',')[0]));
                system.debug('Days=====================================================>'+integer.valueof(days));
                nextScheduleDate = Date.newInstance(integer.valueof(dateExpression.split(',')[1]),integer.valueof(dateExpression.split(',')[0]),integer.valueof(days));
                system.debug('Days=====================================================>'+nextScheduleDate);
                if(nextScheduleDate <= system.today())
                {
                    nextScheduleDate = Date.newInstance(integer.valueof(dateExpression.split(',')[1]),integer.valueof(dateExpression.split(',')[0])+1,integer.valueof(days));
                     system.debug('Days=====================================================>'+nextScheduleDate);
                }
            }
            if(cronExpression.split(' ')[3].contains('-'))
            {
                expressionUpdate= cronExpression.split(' ')[0]+' '+cronExpression.split(' ')[1]+' '+cronExpression.split(' ')[2]+' '+cronExpression.split(' ')[3].split('-')[0]+'-'+lastDay+' '+cronExpression.split(' ')[4]+' '+cronExpression.split(' ')[5]+' '+cronExpression.split(' ')[6];
                if(string.valueOf(lastDay)!=null)
                {
                    opp.Lastcreateddayschedule__c= string.valueOf(lastDay);
                }
            }
            else if(cronExpression.split(' ')[3].contains('*'))
            {
                expressionUpdate= cronExpression.split(' ')[0]+' '+cronExpression.split(' ')[1]+' '+cronExpression.split(' ')[2]+' '+lastDay+' '+cronExpression.split(' ')[4]+' '+cronExpression.split(' ')[5]+' '+cronExpression.split(' ')[6];
                if(string.valueOf(lastDay)!=null)
                {
                    opp.Lastcreateddayschedule__c= string.valueOf(lastDay);
                }
                
            }
            else if(cronExpression.split(' ')[3].contains('?'))
            {
                expressionUpdate= cronExpression.split(' ')[0]+' '+cronExpression.split(' ')[1]+' '+cronExpression.split(' ')[2]+' '+lastDay+' '+cronExpression.split(' ')[4]+' '+cronExpression.split(' ')[5]+' '+cronExpression.split(' ')[6];
                if(string.valueOf(lastDay)!=null)
                {
                    opp.Lastcreateddayschedule__c= string.valueOf(lastDay);
                }
                
            }
            system.debug('Days=====================================================>'+nextScheduleDate);
            if(nextScheduleDate!=null)
            {
                opp.NextScheduledDate__c = nextScheduleDate;
            }
            updateOpportunity.add(opp);
        }
        //system.debug('FFFFFFFFFFFFFFFFFFFFFFFFFFF 1111'+listOfDays);
        
        //system.debug('LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'+scheduledDatelist);
        update updateOpportunity;
        
		integer f;
        system.debug('Map==============================================================='+mapDateOpportunities);
        map<date, list<Opportunity>> cloneOpportunity = new map<date, list<Opportunity>>(); 
        
        for(Date dateOpp:mapDateOpportunities.keySet())
        {
            for(Opportunity opp:mapDateOpportunities.get(dateOpp))
            {
                if(dateOpp==system.today())
                {
                    if(cloneOpportunity.get(system.today())==null)
                    {
                        cloneOpportunity.put(system.today(), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today()).add(opp);
                }
                else if(dateOpp==system.today().addDays(1))
                {
                    if(cloneOpportunity.get(system.today().addDays(1))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(1), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(1)).add(opp);
                }
                else if(dateOpp==system.today().addDays(2))
                {
                    if(cloneOpportunity.get(system.today().addDays(2))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(2), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(2)).add(opp);
                }
                else if(dateOpp==system.today().addDays(3))
                {
                    if(cloneOpportunity.get(system.today().addDays(3))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(3), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(3)).add(opp);
                }
                else if(dateOpp==system.today().addDays(4))
                {
                    if(cloneOpportunity.get(system.today().addDays(4))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(4), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(4)).add(opp);
                }
                else if(dateOpp==system.today().addDays(5))
                {
                    if(cloneOpportunity.get(system.today().addDays(5))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(5), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(5)).add(opp);
                }
                else if(dateOpp==system.today().addDays(6))
                {
                    if(cloneOpportunity.get(system.today().addDays(6))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(6), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(6)).add(opp);
                }
                else if(dateOpp==system.today().addDays(7))
                {
                    if(cloneOpportunity.get(system.today().addDays(7))==null)
                    {
                        cloneOpportunity.put(system.today().addDays(7), new list<Opportunity>());
                    }
                    cloneOpportunity.get(system.today().addDays(7)).add(opp);
                }
            }
            
        }
        system.debug('Clone_Opportunity===========================================================>'+cloneOpportunity);
      	RepeatOpportunties.RepeatOpportunties(cloneOpportunity);
        return scheduledDatelist;
    }
    public Integer currentWeekOfMonth( Date todaysDate)
    { 
        Date currentDate = todaysDate;
        Integer weekCount = 0;
        Integer startWeekResidue = 0;
        Integer endWeekResidue = 0;
        Date dt = currentDate.toStartOfMonth().addDays(-1);
        Date dtFirstWeekend = dt.toStartOfWeek().addDays(6);
        startWeekResidue = dt.daysBetween(dtFirstWeekend); 
        Date dtLastWeekend = currentDate.toStartOfWeek().addDays(-1);
        endWeekResidue = dtLastWeekend.daysBetween(currentDate);
        weekCount = (currentDate.day() - (startWeekResidue + endWeekResidue))/7;
        weekCount += (startWeekResidue > 0 ? 1:0)+(endWeekResidue > 0 ? 1:0);
        System.debug(weekCount);
        return weekCount;
    }


}