public with sharing class demo_ParseAgentResponsePortingStatus {
    @AuraEnabled
    public Static Map<String, Object> parseAgentResponsePortingStatus(String agentResponse) {
        // Create inputs       
        //Map<String, String> inputContact = new Map<String, String>();
        //inputContact.put('id', contactId);

        //ConnectApi.WrappedValue contactIdWrappedValue = new ConnectApi.WrappedValue();
        //contactIdWrappedValue.value = inputContact;

        ConnectApi.WrappedValue userPromptWrappedValue = new ConnectApi.WrappedValue();
        userPromptWrappedValue.value = agentResponse;

        Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
        //inputParams.put('Input:contactId', contactIdWrappedValue);
        inputParams.put('Input:ctn', userPromptWrappedValue);
        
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
                'demo_porting_request_list',
                executeTemplateInput
            );

            system.debug('generationsOutput1-------' + generationsOutput);
            system.debug('generationsOutput2-------' + generationsOutput.generations);
            system.debug('generationsOutput3-------' + generationsOutput.generations[0]);

            ConnectApi.EinsteinLLMGenerationItemOutput response = generationsOutput.generations[0];

            system.debug('escapeEcmaScript-------' + response.text.replace('\u00A0', '').replace('`', ''));
            
            Map<String, Object> jsonResponse =    (Map<String, Object>) JSON.deserializeUntyped(response.text.replace('\u00A0', '').replace('`', ''));
            return jsonResponse;
        } catch (Exception e) {
            System.debug(e.getMessage());
            throw e;
        }
    }
}