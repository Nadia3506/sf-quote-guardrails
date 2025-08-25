public with sharing class ApprovalConsoleController {
    public class SimpleOpp {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public Decimal amount;
        @AuraEnabled public String stage;
        @AuraEnabled public String description;
    }

    @AuraEnabled(cacheable=true)
    public static List<SimpleOpp> listLargeOpps(){
        List<SimpleOpp> out = new List<SimpleOpp>();
        for (Opportunity o : [
            SELECT Id, Name, Amount, StageName, Description
            FROM Opportunity
            WHERE Amount != null AND Amount > 50000 AND IsClosed = false
            ORDER BY Amount DESC
            LIMIT 200
        ]) {
            SimpleOpp s = new SimpleOpp();
            s.id = o.Id;
            s.name = o.Name;
            s.amount = o.Amount;
            s.stage = o.StageName;
            s.description = o.Description;
            out.add(s);
        }
        return out;
    }

    @AuraEnabled
    public static void markApproved(Id oppId){
        if (oppId == null) return;
        Opportunity o = [SELECT Id, Description FROM Opportunity WHERE Id=:oppId LIMIT 1];
        String d = o.Description == null ? '' : o.Description;
        if (!d.contains('[APPROVED]')) d += (d==''? '' : ' ') + '[APPROVED]';
        update new Opportunity(Id=o.Id, Description=d);
    }

    @AuraEnabled
    public static void markRejected(Id oppId){
        if (oppId == null) return;
        Opportunity o = [SELECT Id, Description FROM Opportunity WHERE Id=:oppId LIMIT 1];
        String d = o.Description == null ? '' : o.Description;
        if (!d.contains('[REJECTED]')) d += (d==''? '' : ' ') + '[REJECTED]';
        update new Opportunity(Id=o.Id, Description=d);
    }
}