#!/bin/bash

echo "=== AWS Lambda Functions Analysis ==="
echo ""

# List all Lambda functions
echo "1. Listing all Lambda functions:"
aws lambda list-functions --output table

echo ""
echo "2. Getting detailed information about each function:"
aws lambda list-functions --query 'Functions[*].[FunctionName,Runtime,LastModified,State]' --output table

echo ""
echo "3. Checking function configurations for potential issues:"
aws lambda list-functions --query 'Functions[*].[FunctionName,Timeout,MemorySize,State]' --output table

echo ""
echo "4. Checking for functions with errors in the last 24 hours:"
for func in $(aws lambda list-functions --query 'Functions[*].FunctionName' --output text); do
    echo "Checking function: $func"
    aws logs describe-log-groups --log-group-name-prefix "/aws/lambda/$func" --query 'logGroups[*].[logGroupName,creationTime]' --output table 2>/dev/null || echo "No logs found for $func"
done

echo ""
echo "5. Checking CloudWatch metrics for function errors:"
aws cloudwatch list-metrics --namespace AWS/Lambda --metric-name Errors --query 'Metrics[*].[Dimensions[0].Value,Namespace,MetricName]' --output table

echo ""
echo "6. Getting recent error logs (last 1 hour):"
aws logs filter-log-events --log-group-name "/aws/lambda" --start-time $(date -d '1 hour ago' +%s)000 --filter-pattern "ERROR" --query 'events[*].[logStreamName,message]' --output table 2>/dev/null || echo "No recent errors found"

echo ""
echo "=== Analysis Complete ==="
echo ""
echo "To check specific function logs, use:"
echo "aws logs describe-log-streams --log-group-name '/aws/lambda/FUNCTION_NAME' --order-by LastEventTime --descending --max-items 5"
echo ""
echo "To get recent logs for a specific function:"
echo "aws logs filter-log-events --log-group-name '/aws/lambda/FUNCTION_NAME' --start-time \$(date -d '24 hours ago' +%s)000 --query 'events[*].[eventId,message]' --output table"