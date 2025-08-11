page 50100 "DYF Copilot"

{
    PageType = PromptDialog;
    Extensible = false;
    ApplicationArea = All;
    SourceTable = "Customer";
    SourceTableTemporary = true;
    Caption = 'Copilot AI Partite Clienti';
    IsPreview = true;

    layout
    {
        area(Prompt)
        {

            part(custLedgerEntries; "Cust Ledger Entries Copilot")
            {
                Caption = 'Partite Cliente Chiuse';
            }
            part(custLedgerEntriesOpen; "Cust Ledger Entries Copilot")
            {
                Caption = 'Seleziona Partite Cliente Aperte';
            }
        }
        area(Content)
        {
            field(Response; Response)
            {
                ShowCaption = false;
                MultiLine = true;
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(SystemActions)
        {
            systemaction(Generate)
            {
                Caption = 'Generate', Comment = 'ITA="Genera"';;
                trigger OnAction()
                var
                    Copilot: Codeunit "DYF Copilot";
                    CopilotCustLedgerEntries: Record "Copilot Cust Ledger Entries";
                    CopilotCustLedgerEntriesOpen: Record "Copilot Cust Ledger Entries";
                begin
                    CurrPage.custLedgerEntries.Page.GetRecords(CopilotCustLedgerEntries);
                    CurrPage.custLedgerEntriesOpen.Page.GetRecords(CopilotCustLedgerEntriesOpen);
                    Response := Copilot.Generate(CopilotCustLedgerEntries, CopilotCustLedgerEntriesOpen);
                    CurrPage.Update();
                end;
            }
            systemaction(OK)
            {
                Caption = 'Confirm', Comment = 'ITA="Conferma"';
                ToolTip = 'Add suggestion to the database.';
            }
            systemaction(Cancel)
            {
                Caption = 'Discard' , Comment = 'ITA="Cancella"';
                ToolTip = 'Discard suggestion proposed by Dynamics 365 Copilot.';
            }
            systemaction(Regenerate)
            {
                Caption = 'Regenerate', Comment = 'ITA="Rigenera"';
                ToolTip = 'Regenerate proposal with Dynamics 365 Copilot.';
                trigger OnAction()
                var
                    Copilot: Codeunit "DYF Copilot";
                    CopilotCustLedgerEntries: Record "Copilot Cust Ledger Entries";
                    CopilotCustLedgerEntriesOpen: Record "Copilot Cust Ledger Entries";
                begin
                    CurrPage.custLedgerEntries.Page.GetRecords(CopilotCustLedgerEntries);
                    CurrPage.custLedgerEntriesOpen.Page.GetRecords(CopilotCustLedgerEntriesOpen);
                    Response := Copilot.Generate(CopilotCustLedgerEntries, CopilotCustLedgerEntriesOpen);
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Copilot: Codeunit "DYF Copilot";
        CustLedgerEntries: Record "Cust. Ledger Entry";
        CustLedgerEntriesCopilot: Page "Cust Ledger Entries Copilot";
    begin
        Copilot.RegisterCapability();
        CurrPage.custLedgerEntries.Page.Load(CustomerNo, false);
        CurrPage.custLedgerEntriesOpen.Page.Load(CustomerNo, true);
    end;

    var
        UserInput: Text;
        Response: Text;
        CustomerNo: text;

    internal procedure SetCustomerNo(_CustomerNo: Code[20])
    begin
        CustomerNo := _CustomerNo;
    end;
}