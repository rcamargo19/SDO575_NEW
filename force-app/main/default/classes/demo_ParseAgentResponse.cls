public with sharing class demo_ParseAgentResponse {
    @AuraEnabled
    public Static Map<String, Object> parseAgentResponse(String agentResponse) {
        // Create inputs       
        //Map<String, String> inputContact = new Map<String, String>();
        //inputContact.put('id', contactId);

        //ConnectApi.WrappedValue contactIdWrappedValue = new ConnectApi.WrappedValue();
        //contactIdWrappedValue.value = inputContact;

        ConnectApi.WrappedValue userPromptWrappedValue = new ConnectApi.WrappedValue();
        userPromptWrappedValue.value = agentResponse;

        Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
        //inputParams.put('Input:contactId', contactIdWrappedValue);
        inputParams.put('Input:agentResponse', userPromptWrappedValue);
        
        // Configure invocation parameters
        ConnectApi.EinsteinPromptTemplateGenerationsInput executeTemplateInput = new ConnectApi.EinsteinPromptTemplateGenerationsInput();
        executeTemplateInput.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
        executeTemplateInput.additionalConfig.applicationName = 'PromptBuilderPreview';
        executeTemplateInput.isPreview = false;
        executeTemplateInput.inputParams = inputParams;

        system.debug('input params-------' + executeTemplateInput.inputParams);

        try {
            // Call the service
            ConnectApi.EinsteinPromptTemplateGenerationsRepresentation generationsOutput = ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                'demo_ParseAgentReponse',
                executeTemplateInput
            );

            system.debug('generationsOutput-------' + generationsOutput);
            system.debug('generationsOutput-------' + generationsOutput.generations);
            system.debug('generationsOutput-------' + generationsOutput.generations[0]);

            ConnectApi.EinsteinLLMGenerationItemOutput response = generationsOutput.generations[0];

            system.debug('escapeEcmaScript-------' + response.text.replace('\u00A0', ''));
            Map<String, Object> jsonResponse =    (Map<String, Object>) JSON.deserializeUntyped(response.text.replace('\u00A0', ''));
            return jsonResponse;
        } catch (Exception e) {
            System.debug(e.getMessage());
            throw e;
        }
    }
}