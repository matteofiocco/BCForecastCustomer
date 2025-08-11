codeunit 50100 "DYF Copilot"
{
    trigger OnRun()
    begin

    end;

    procedure RegisterCapability()
    var
        CopilotCapability: Codeunit "Copilot Capability";
        LearnMoreUrlTxt: Label 'test', locked = true;
    begin
        if not CopilotCapability.IsCapabilityRegistered(Enum::"Copilot Capability"::"Copilot Partite Clienti") then
            CopilotCapability.RegisterCapability(Enum::"Copilot Capability"::"Copilot Partite Clienti", Enum::"Copilot Availability"::Preview, LearnMoreUrlTxt);
    end;

    procedure Generate(var CopilotCustLedgerEntries: Record "Copilot Cust Ledger Entries"; var CopilotCustLedgerEntriesOpen: Record "Copilot Cust Ledger Entries"): Text
    var
        AzureOpenAI: Codeunit "Azure OpenAI";
        AOAIOperationResponse: Codeunit "AOAI Operation Response";
        AOAIChatCompletionParams: Codeunit "AOAI Chat Completion Params";
        AOAIChatMessages: Codeunit "AOAI Chat Messages";
        Result: Text;
        Prompt: text;
    begin
        SetAuthoration(AzureOpenAI);

        AOAIChatCompletionParams.SetMaxTokens(4096);
        AOAIChatCompletionParams.SetTemperature(0);

        AzureOpenAI.SetCopilotCapability(Enum::"Copilot Capability"::"Copilot Partite Clienti");
        AOAIChatMessages.AddSystemMessage(GetSystemPrompt());

        Prompt := GetUserPrompt(CopilotCustLedgerEntries, CopilotCustLedgerEntriesOpen);
        AOAIChatMessages.AddUserMessage(Prompt);

        AzureOpenAI.GenerateChatCompletion(AOAIChatMessages, AOAIChatCompletionParams, AOAIOperationResponse);

        if AOAIOperationResponse.IsSuccess() then
            Result := AOAIChatMessages.GetLastMessage()
        else
            Error(AOAIOperationResponse.GetError());

        exit(Result);
    end;

    local procedure SetAuthoration(var OpenAzureAI: Codeunit "Azure OpenAI")
    var
        Endpoint: Text;
        Deployment: Text;
        [NonDebuggable]
        APIKey: Text;
    begin
        IsolatedStorage.Get('Copilot-Endpoint', Endpoint);
        IsolatedStorage.Get('Copilot-Deployment', Deployment);
        IsolatedStorage.Get('Copilot-ApiKey', ApiKey);

        OpenAzureAI.SetAuthorization(Enum::"AOAI Model Type"::"Chat Completions", Endpoint, Deployment, APIKey);
    end;

    local procedure GetSystemPrompt() SystemPrompt: Text
    begin
    SystemPrompt += 'L''utente fornirà una fattura di vendita con una data di scadenza e un elenco di fatture di vendita già pagate. Il tuo compito è trovare la data migliore possibile in cui il cliente effettuerà il pagamento.';
SystemPrompt += 'Prova a suggerire diverse date.';
    end;

    local procedure GetUserPrompt(var CopilotCustLedgerEntries: Record "Copilot Cust Ledger Entries"; var CopilotCustLedgerEntriesOpen: Record "Copilot Cust Ledger Entries") UserPrompt: Text
    var
        Newline: Char;
    begin
        if CopilotCustLedgerEntries.FindSet() then
            repeat
                UserPrompt += 'Fattura ' + CopilotCustLedgerEntries."Document No." + ' è scaduta il ' + format(CopilotCustLedgerEntries."Due Date") + ' and paid on ' + format(CopilotCustLedgerEntries."Closed at Date") + '. ' + Newline;
            until CopilotCustLedgerEntries.Next() = 0;

        UserPrompt += Newline;

        UserPrompt += 'Qual è la data di pagamento della Fattura di Vendita ' + CopilotCustLedgerEntriesOpen."Document No." + ' con data di scadenza ' + format(CopilotCustLedgerEntriesOpen."Due Date") + '?';

    end;

}