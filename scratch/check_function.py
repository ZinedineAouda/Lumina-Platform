
import http.client
import json

def check_function():
    url = "ckfqpfvacorodsjxckja.supabase.co"
    conn = http.client.HTTPSConnection(url)
    
    # Just a ping to see if it exists
    conn.request("POST", "/functions/v1/notify_parent", body=json.dumps({"ping": True}))
    response = conn.getresponse()
    print(f"Status: {response.status}")
    print(f"Reason: {response.reason}")
    print(f"Data: {response.read().decode()}")

if __name__ == "__main__":
    check_function()
