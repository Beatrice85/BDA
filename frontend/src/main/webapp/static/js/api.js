const API_URL = 'http://localhost:5000/api';

async function fetchData(endpoint) {
    try {
        const response = await fetch(`${API_URL}/${endpoint}`);
        if (!response.ok) {
            console.error(`HTTP error! status: ${response.status}`);
            return null;
        }
        return await response.json();
    } catch (e) {
        console.error("Could not fetch data: ", e);
        return null;
    }
}

async function postData(endpoint, data) {
    try {
        const response = await fetch(`${API_URL}/${endpoint}`, {
            method: 'POST',
            headers: { 
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(data)
        });
        if (!response.ok) {
            const errorData = await response.json();
            console.error("Post failed: ", errorData);
            return null;
        }
        return await response.json();
    } catch (e) {
        console.error("Could not post data: ", e);
        return null;
    }
}
