async function showUser() {
    const response = await fetch('/api/me');
    if (!response.ok) {
      return; // ikke logget inn, lenken "Logg inn" blir stående
    }
    const user = await response.json();
  
    const userInfo = document.getElementById('user-info');
    userInfo.textContent = `Logget inn som ${user.name} `;
  
    const button = document.createElement('button');
    button.textContent = 'Logg ut';
    button.addEventListener('click', logout);
    userInfo.appendChild(button);
  
    if (user.role === 'admin') {
      const link = document.createElement('a');
      link.href = 'add-room.html';
      link.textContent = 'Legg til rom';
      userInfo.append(' ', link);
    }
  }
  
  async function logout() {
    await fetch('/api/logout', { method: 'POST' });
    location.reload();
  }
  
  async function showRooms() {
    const list = document.getElementById('rooms-list');
    list.innerHTML = '<li>Laster ...</li>';
  
    try {
      const response = await fetch('/api/rooms');
      if (!response.ok) {
        throw new Error('Serveren svarte med en feil');
      }
      const rooms = await response.json();
  
      list.innerHTML = '';
      for (const room of rooms) {
        const li = document.createElement('li');
        li.textContent = `${room.name} (${room.location}) – hver ${room.cleaning_interval_days}. dag`;
        list.appendChild(li);
      }
    } catch (error) {
      list.innerHTML = '<li>Klarte ikke å hente rommene</li>';
    }
  }
  
  showRooms();
  showUser();