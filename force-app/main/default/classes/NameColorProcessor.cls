public class NameColorProcessor {
    
    // Input class to receive the name
    public class InputVariables {
        @InvocableVariable(required=true label='Person Name' description='Name to process')
        public String name;
    }
    
    // Output class to return the color
    public class Results {
        @InvocableVariable(label='Color Result' description='Color based on the name')
        public String color;
    }
    
    @InvocableMethod(label='Get Color By Name' 
                     description='Returns a color based on the input name')
    public static List<Results> getColorByName(List<InputVariables> inputs) {
        List<Results> outputList = new List<Results>();
        
        for(InputVariables input : inputs) {
            Results result = new Results();
            
            // Process the name and assign color
            if(input.name == 'Abel') {
                result.color = 'blue';
            } else if(input.name == 'Cain') {
                result.color = 'green';
            } else {
                result.color = 'black';
            }
            
            outputList.add(result);
        }
        
        return outputList;
    }
}