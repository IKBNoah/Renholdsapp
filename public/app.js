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
        li.textContent = `${room.name} (${room.location}) – hver${room.cleaning_interval_days}. dag`;
        list.appendChild(li);
      }
    } catch (error) {
      list.innerHTML = '<li>Klarte ikke å hente rommene</li>';
    }
  }
  
  showRooms();