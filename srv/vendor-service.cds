using { capstone.invoice as db } from '../db/schema';

@requires: 'VendorManager'
service VendorManagerService @(path:'/vendor') {

    @readonly
    entity Vendors as projection on db.Vendors;

    @odata.draft.enabled
    entity Invoices as projection on db.Invoices 
    actions {
        action submitInvoice();
    };

    entity InvoiceItems as projection on db.InvoiceItems;

    entity Attachments as projection on db.Attachments;

    entity ApprovalHistory as projection on db.ApprovalHistory;


}