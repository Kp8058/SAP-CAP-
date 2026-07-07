namespace capstone.invoice;

using {
    cuid,
    managed,
    Currency
} from '@sap/cds/common';

/* ===========================
   ENUMS
   =========================== */

type VendorStatus : String enum {
    PENDING;
    APPROVED;
    SUSPENDED;
    DELETED;
}

type InvoiceStatus : String enum {
    DRAFT;
    SUBMITTED;
    APPROVED;
    REJECTED;
    PAID;
}

type ApprovalAction : String enum {
    SUBMITTED;
    APPROVED;
    REJECTED;
}

/* ===========================
   VENDORS
   =========================== */

entity Vendors : cuid, managed {

    vendorCode          : String(20);

    vendorName          : String(20);

    email               : String(120);

    phone               : String(30);

    address             : String(255);

    city                : String(80);

    state               : String(80);

    country             : String(3);

    postalCode          : String(15);

    taxId               : String(40);

    currency            : Currency;

    externalSystemId    : String(50);

    assignedManager     : String(100);

    status              : VendorStatus default 'PENDING';


    invoices            : Composition of many Invoices
                            on invoices.vendor = $self;
}

/* ===========================
   INVOICE HEADER
   =========================== */

entity Invoices : cuid, managed {

    invoiceNumber       : String(20);

    vendor              : Association to Vendors;

    invoiceDate         : Date @mandatory;

    dueDate             : Date @mandatory;

    amount              : Decimal(15,2) ;

    currency            : Currency;

    status              : InvoiceStatus default 'DRAFT';
    statusCriticality   : Integer;

    submittedBy         : String(100);

    submittedAt         : Timestamp;

    approvedBy          : String(100);

    approvedAt          : Timestamp;

    rejectedBy          : String(100);

    rejectedAt          : Timestamp;

    approvalComments    : String(500);

    rejectionReason     : String(500);

    items               : Composition of many InvoiceItems
                            on items.invoice = $self;

    attachments         : Composition of many Attachments
                            on attachments.invoice = $self;

    history             : Composition of many ApprovalHistory
                            on history.invoice = $self;
}

/* ===========================
   LINE ITEMS
   =========================== */

entity InvoiceItems : cuid, managed {

    invoice             : Association to Invoices;

    lineNumber          : Integer;

    description         : String(255);

    quantity            : Decimal(13,2);

    unitPrice           : Decimal(15,2);

    totalAmount         : Decimal(15,2);
}

/* ===========================
   ATTACHMENTS
   =========================== */

entity Attachments : cuid, managed {

    invoice             : Association to Invoices;

    fileName            : String(255);

    mediaType           : String(100);

    fileSize            : Integer;

    uploadedBy          : String(100);

    uploadedAt          : Timestamp;
}

/* ===========================
   APPROVAL HISTORY
   =========================== */

entity ApprovalHistory : cuid, managed {

    invoice             : Association to Invoices;

    action              : ApprovalAction;

    actor               : String(100);

    actionTime          : Timestamp;

    comments            : String(500);
}