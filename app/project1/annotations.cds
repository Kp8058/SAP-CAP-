using AdminService as service from '../../srv/admin-service';
annotate service.Invoices with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'Invoice Number',
                Value : invoiceNumber,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Invoice Date',
                Value : invoiceDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Due Date',
                Value : dueDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Amount',
                Value : amount,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Currency Code',
                Value : currency_code,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Status',
                Value : status,
                Criticality : statusCriticality
            },
            {
                $Type : 'UI.DataField',
                Value : createdAt,
                Label : '{i18n>Created At}',
            },
            {
                $Type : 'UI.DataField',
                Value : createdBy,
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : 'General Information',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'LineItems',
            ID : 'LineItems',
            Target : 'items/@UI.LineItem#LineItems',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Attachments',
            ID : 'Attachments',
            Target : 'attachments/@UI.LineItem#Attachments',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Approval History',
            ID : 'ApprovalHistory',
            Target : 'history/@UI.LineItem#ApprovalHistory',
        },
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'Invoice Number',
            Value : invoiceNumber,
        },
        {
            $Type : 'UI.DataField',
            Value : vendor.vendorName,
            Label : 'Vendor Name',
        },
        {
            $Type : 'UI.DataField',
            Label : 'Invoice Date',
            Value : invoiceDate,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Due Date',
            Value : dueDate,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Amount',
            Value : amount,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Currency Code',
            Value : currency_code,
        },
        {
            $Type : 'UI.DataField',
            Value : status,
            Criticality : statusCriticality,

        },
    ],
    UI.SelectionFields : [
        status,
        invoiceDate,
        vendor.vendorCode,
    ],
    UI.PresentationVariant #vh_Invoices_invoiceDate : {
        $Type : 'UI.PresentationVariantType',
        SortOrder : [
            {
                $Type : 'Common.SortOrderType',
                Property : invoiceDate,
                Descending : true,
            },
        ],
    },
);

annotate service.Invoices with {
    vendor @Common.ValueList : {
        $Type : 'Common.ValueListType',
        CollectionPath : 'Vendors',
        Parameters : [
            {
                $Type : 'Common.ValueListParameterInOut',
                LocalDataProperty : vendor_ID,
                ValueListProperty : 'ID',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'vendorCode',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'vendorName',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'email',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'phone',
            },
        ],
    }
};

annotate service.Vendors with {
    vendorCode @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Vendors',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : vendorCode,
                    ValueListProperty : 'vendorCode',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
        Common.Label : 'Vendor Code',
)};

annotate service.Invoices with @(
    UI.Identification: [
        {
            $Type : 'UI.DataFieldForAction',
            Action : 'AdminService.submitInvoice',
            Label : 'Submit'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action : 'AdminService.approveInvoice',
            Label : 'Approve'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action : 'AdminService.rejectInvoice',
            Label : 'Reject'
        }
    ]
);
annotate service.InvoiceItems with @(
    UI.LineItem #LineItems : [
        {
            $Type : 'UI.DataField',
            Value : ID,
            Label : 'ID',
        },
        {
            $Type : 'UI.DataField',
            Value : invoice_ID,
            Label : 'invoice_ID',
        },
        {
            $Type : 'UI.DataField',
            Value : quantity,
            Label : 'Quantity',
        },
        {
            $Type : 'UI.DataField',
            Value : unitPrice,
            Label : 'Unit Price',
        },
        {
            $Type : 'UI.DataField',
            Value : totalAmount,
            Label : 'Total Amount',
        },
    ]
);

annotate service.Invoices with {
    status @(
        Common.Label : '{i18n>Status}',
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Invoices',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : status,
                    ValueListProperty : 'status',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
        )
};



annotate service.Invoices with {
    invoiceDate @(
        Common.Label : 'Invoice Date',
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Invoices',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : invoiceDate,
                    ValueListProperty : 'invoiceDate',
                },
            ],
            PresentationVariantQualifier : 'vh_Invoices_invoiceDate',
        },
        Common.ValueListWithFixedValues : true,
    )
};

annotate service.Attachments with @(
    UI.LineItem #Attachments : [
        {
            $Type : 'UI.DataField',
            Value : fileName,
            Label : 'File Name',
        },
        {
            $Type : 'UI.DataField',
            Value : fileSize,
            Label : 'File Size',
        },
        {
            $Type : 'UI.DataField',
            Value : uploadedAt,
            Label : 'Uploaded At',
        },
        {
            $Type : 'UI.DataField',
            Value : uploadedBy,
            Label : 'Uploaded By',
        },
    ]
);

annotate service.Attachments with {
    fileName @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Attachments',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : fileName,
                    ValueListProperty : 'fileName',
                },
            ],
            Label : 'File Name',
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.Attachments with {
    fileSize @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Attachments',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : fileSize,
                    ValueListProperty : 'fileSize',
                },
            ],
            Label : 'File Size',
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.Attachments with {
    uploadedAt @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Attachments',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : uploadedAt,
                    ValueListProperty : 'uploadedAt',
                },
            ],
            Label : 'Uploaded At',
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.Attachments with {
    uploadedBy @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Attachments',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : uploadedBy,
                    ValueListProperty : 'uploadedBy',
                },
            ],
            Label : 'Uploaded By',
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.ApprovalHistory with @(
    UI.LineItem #ApprovalHistory : [
        {
            $Type : 'UI.DataField',
            Value : invoice.history.action,
            Label : 'Action',
        },
        {
            $Type : 'UI.DataField',
            Value : invoice.history.actor,
            Label : 'Actor',
        },
        {
            $Type : 'UI.DataField',
            Value : actionTime,
            Label : 'Action Time',
        },
        {
            $Type : 'UI.DataField',
            Value : comments,
            Label : 'Comments',
        },
    ]
);

annotate service.ApprovalHistory with {
    action @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'ApprovalHistory',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : action,
                    ValueListProperty : 'action',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.ApprovalHistory with {
    actor @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'ApprovalHistory',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : actor,
                    ValueListProperty : 'actor',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.ApprovalHistory with {
    actionTime @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'ApprovalHistory',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : actionTime,
                    ValueListProperty : 'actionTime',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.ApprovalHistory with {
    comments @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'ApprovalHistory',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : comments,
                    ValueListProperty : 'comments',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.Vendors with {
    vendorName @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Vendors',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : vendorName,
                    ValueListProperty : 'vendorName',
                },
            ],
        },
        Common.ValueListWithFixedValues : true,
)};

