const BASE_URL = 'http://localhost:5000/api';

function getCurrentUser() {
    const userStr = localStorage.getItem('stockpro_user');
    return userStr ? JSON.parse(userStr) : null;
}

function checkAuth() {
    const user = getCurrentUser();
    if (!user && !window.location.pathname.endsWith('login.jsp')) {
        window.location.href = 'login.jsp';
    }
    return user;
}

async function fetchData(endpoint) {
    checkAuth();
    try {
        const response = await fetch(`${BASE_URL}/${endpoint}`);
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
    const user = checkAuth();
    if (user) {
        data.current_user = user.username;
    }
    try {
        const response = await fetch(`${BASE_URL}/${endpoint}`, {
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
