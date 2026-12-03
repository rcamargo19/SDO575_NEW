public class AgentIAInvoker {
    public static void invokeJavaAction() {
        try {
          
            // Create an instance of the invocable action with type ‘generateAiAgentResponse’ and name ‘Agentforce_Service_Agent_new’
            Invocable.Action action = Invocable.Action.createCustomAction('generateAiAgentResponse', 'Agentforce_for_service_demo');
           
            action.setInvocationParameter('userMessage', 'port the number 9724567114');
           
            // Execute the action
            List<Invocable.Action.Result> results = action.invoke();
            Invocable.Action.Result result = results[0];
 
            // Handle the response
            if (result.isSuccess()) {
                System.debug('result: ' + result);
                // Retrieve the Session id and Agent Response
                System.debug('Output Session Id: ' + result.getOutputParameters().get('sessionId'));
                System.debug('Output Agent Response: ' + result.getOutputParameters().get('agentResponse'));
 
            } else {
                System.debug('Java action execution failed: ' + result.getErrors());
            }
        } catch (Exception e) {
            System.debug('Error invoking Java action: ' + e.getMessage());
        }
    }
 }