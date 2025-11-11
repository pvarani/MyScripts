Add-Type -AssemblyName System.Web

#Requires -Version 3.0

# Define the IP address and port for the server to listen on.
# 'localhost' means it will only be accessible from the machine it's running on.
# You can change 'localhost' to a specific IP address of your machine to make it accessible
# from other devices on your network (e.g., '192.168.1.100').
# Make sure the port is not already in use by another application.
$ipAddress = "localhost"
$port = 8080
$prefix = "http://$($ipAddress):$($port)/"

# Create a new HttpListener object
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

Write-Host "Starting web server on $prefix"
Write-Host "Press CTRL+C to stop the server."

try {
    # Start listening for incoming requests
    $listener.Start()

    # Loop indefinitely to handle incoming requests
    while ($listener.IsListening) {
        try {
            # Wait for an incoming request. This call blocks until a request is received.
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response

            # Log the request details to the console
            Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - Request received : $($request.HttpMethod) $($request.Url.AbsolutePath) from $($request.RemoteEndPoint)"

            # Prepare the HTML response content
            $htmlContent = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PowerShell Web Server</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f0f0f0; text-align: center; }
        .container { background-color: #fff; padding: 20px; border-radius: 8px; box-shadow: 0 0 10px rgba(0,0,0,0.1); display: inline-block;}
        h1 { color: #333; }
        p { color: #555; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Hello from PowerShell!</h1>
        <p>This page is served by a simple PowerShell web server.</p>
        <p>Requested URL: $([System.Web.HttpUtility]::HtmlEncode($request.Url.AbsolutePath))</p>
        <p>Client IP: $([System.Web.HttpUtility]::HtmlEncode($request.RemoteEndPoint.Address))</p>
    </div>
</body>
</html>
"@

            # Convert the HTML string to bytes
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($htmlContent)

            # Set the response properties
            $response.ContentType = "text/html; charset=utf-8"
            $response.ContentLength64 = $buffer.Length
            $response.StatusCode = 200 # OK

            # Write the response to the output stream
            $response.OutputStream.Write($buffer, 0, $buffer.Length)

            # Close the response stream
            $response.OutputStream.Close() # Important: This sends the response to the client

        }
        catch {
            # Handle errors during request processing
            Write-Error "Error processing request: $($_.Exception.Message)"
            if ($context -and $context.Response) {
                try {
                    $errorMessage = "<html><body><h1>Server Error</h1><p>$($_.Exception.Message)</p></body></html>"
                    $errorBuffer = [System.Text.Encoding]::UTF8.GetBytes($errorMessage)
                    $context.Response.ContentType = "text/html; charset=utf-8"
                    $context.Response.ContentLength64 = $errorBuffer.Length
                    $context.Response.StatusCode = 500 # Internal Server Error
                    $context.Response.OutputStream.Write($errorBuffer, 0, $errorBuffer.Length)
                    $context.Response.OutputStream.Close()
                }
                catch {
                    Write-Warning "Failed to send error response to client: $($_.Exception.Message)"
                }
            }
        }
    }
}
catch {
    # Handle errors related to the listener itself (e.g., port already in use)
    Write-Error "An error occurred with the HttpListener: $($_.Exception.Message)"
    Write-Error "Make sure you have administrator privileges if binding to a reserved port or non-localhost IP."
    Write-Error "Also, check if port $port is already in use by another application."
}
finally {
    # Ensure the listener is stopped when the script ends or if an error occurs
    if ($listener -and $listener.IsListening) {
        Write-Host "Stopping web server..."
        $listener.Stop()
        $listener.Close() # Release the resources used by the listener
        Write-Host "Server stopped."
    }
}
