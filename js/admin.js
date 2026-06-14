// ===== Admin Panel JS =====
$(document).ready(function() {
    // Auth check
    $.get('../api/auth.php?action=check', function(d) {
        if (!d.loggedIn || d.role !== 'admin') { window.location.href = '../login.html'; return; }
        $('#adminName').text('Welcome, ' + d.name);
    });
    // Logout
    $('#adminLogout').on('click', function(e) {
        e.preventDefault();
        $.get('../api/auth.php?action=logout', function() { window.location.href = '../login.html'; });
    });
});
