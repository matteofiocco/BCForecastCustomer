pageextension 50100 "DYF CustomerExt" extends "Customer Card"
{
    actions
    {
        addafter(WordTemplate)
        {
            action("DYF Copilot")
            {
                Caption = 'Copilot';
                ApplicationArea = All;
                Image = Sparkle;

                trigger OnAction()
                var
                    Copilot: Page "DYF Copilot";
                    cucopilot: Codeunit "DYF Copilot";
                    CustLedgerEntriesCopilot: Page "Cust Ledger Entries Copilot";
                begin
                    cucopilot.RegisterCapability();
                    
                    Copilot.SetCustomerNo(Rec."No.");
                    Copilot.RunModal();
                end;
            }
        }
    }

}