/* ===== ÉLÉGANCE - Main JavaScript ===== */
const API = 'api/';
const CURRENCY = '₹';

function formatPrice(p) { return CURRENCY + parseFloat(p).toFixed(2); }

// ===== Product Card HTML Generator =====
function renderProductCards(products) {
    let html = '';
    products.forEach(function(p) {
        let badge = '';
        if (p.sale_price) {
            const disc = Math.round(((p.price - p.sale_price) / p.price) * 100);
            badge = '<span class="product-badge">' + disc + '% Off</span>';
        }
        const price = p.sale_price
            ? '<span class="current">' + formatPrice(p.sale_price) + '</span><span class="original">' + formatPrice(p.price) + '</span>'
            : '<span class="current">' + formatPrice(p.price) + '</span>';

        html += '<div class="product-card fade-in">';
        html += '<div class="product-image">';
        html += '<img src="' + (p.image || '') + '" alt="' + p.name + '">' + badge;
        html += '<div class="product-actions">';
        html += '<button class="product-action-btn add-to-cart-btn" data-id="' + p.id + '"><i class="fas fa-shopping-bag"></i></button>';
        html += '<a href="product.html?slug=' + p.slug + '" class="product-action-btn"><i class="fas fa-eye"></i></a>';
        html += '</div></div>';
        html += '<div class="product-info">';
        html += '<div class="product-category">' + (p.category_name || '') + '</div>';
        html += '<h3 class="product-name"><a href="product.html?slug=' + p.slug + '">' + p.name + '</a></h3>';
        html += '<div class="product-price">' + price + '</div>';
        html += '</div></div>';
    });
    return html;
}

$(document).ready(function() {

    // ===== AUTH BAR =====
    $.get(API + 'auth.php?action=check', function(data) {
        let html = '';
        if (data.loggedIn) {
            html += '<a href="#"><i class="fas fa-user"></i> ' + data.name + '</a>';
            if (data.role === 'admin') html += '<a href="admin/index.html"><i class="fas fa-cog"></i> Admin</a>';
            html += '<a href="#" id="logoutBtn"><i class="fas fa-sign-out-alt"></i> Logout</a>';
        } else {
            html += '<a href="login.html"><i class="fas fa-user"></i> Login</a>';
            html += '<a href="register.html"><i class="fas fa-user-plus"></i> Register</a>';
        }
        $('#topBarAuth').html(html);
    });

    // Logout
    $(document).on('click', '#logoutBtn', function(e) {
        e.preventDefault();
        $.get(API + 'auth.php?action=logout', function() { window.location.href = 'login.html'; });
    });

    // ===== CART BADGE =====
    $.get(API + 'cart.php?action=count', function(data) {
        $('#cartBadge').text(data.cartCount || 0);
    });

    // ===== NAVBAR SCROLL =====
    $(window).on('scroll', function() {
        $('#navbar').toggleClass('scrolled', $(this).scrollTop() > 50);
    });

    // ===== MOBILE NAV =====
    $('#navToggle').on('click', function() {
        $('#navLinks').toggleClass('active');
    });

    // ===== LIVE SEARCH =====
    let searchTimer;
    $('#liveSearch').on('input', function() {
        clearTimeout(searchTimer);
        const q = $(this).val().trim();
        if (q.length < 2) { $('#searchResults').removeClass('active').empty(); return; }
        searchTimer = setTimeout(function() {
            $.get(API + 'products.php?action=search&q=' + encodeURIComponent(q), function(data) {
                let html = '';
                if (data.length === 0) {
                    html = '<div class="search-item"><p style="padding:12px;color:#999;">No products found</p></div>';
                } else {
                    data.forEach(function(item) {
                        const price = item.sale_price ? formatPrice(item.sale_price) : formatPrice(item.price);
                        html += '<a href="product.html?slug=' + item.slug + '" class="search-item">';
                        html += '<img src="' + (item.image||'') + '" alt="" style="width:50px;height:50px;object-fit:cover;border-radius:8px;">';
                        html += '<div class="search-item-info"><h4>' + item.name + '</h4><span>' + price + '</span></div></a>';
                    });
                }
                $('#searchResults').html(html).addClass('active');
            });
        }, 300);
    });
    $(document).on('click', function(e) {
        if (!$(e.target).closest('.nav-search').length) $('#searchResults').removeClass('active');
    });

    // ===== ADD TO CART =====
    $(document).on('click', '.add-to-cart-btn', function(e) {
        e.preventDefault();
        const btn = $(this);
        const productId = btn.data('id');
        const size = $('.size-option.active').data('size') || '8';
        const qty = $('#quantityInput').length ? $('#quantityInput').val() : 1;
        btn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin"></i>');
        $.post(API + 'cart.php', { action: 'add', product_id: productId, size: size, quantity: qty }, function(res) {
            if (res.success) {
                $('#cartBadge').text(res.cartCount);
                showToast('success', res.message);
                btn.html('<i class="fas fa-check"></i>');
                setTimeout(function() { btn.prop('disabled', false).html('<i class="fas fa-shopping-bag"></i>'); }, 2000);
            }
        });
    });

    // ===== SIZE SELECTOR =====
    $(document).on('click', '.size-option', function() {
        $('.size-option').removeClass('active');
        $(this).addClass('active');
    });

    // ===== SCROLL ANIMATIONS =====
    window.checkFadeIn = function() {
        $('.fade-in').each(function() {
            if ($(this).offset().top < $(window).scrollTop() + $(window).height() - 80) {
                $(this).addClass('visible');
            }
        });
    };
    $(window).on('scroll', checkFadeIn);
    checkFadeIn();

    // ===== TOAST =====
    window.showToast = function(type, message) {
        const toast = $('<div class="flash-message flash-' + type + '" style="animation:slideDown 0.5s ease;">' +
            '<div class="flash-content"><i class="fas fa-' + (type === 'success' ? 'check-circle' : 'exclamation-circle') + '"></i>' +
            '<span>' + message + '</span></div></div>');
        $('body').append(toast);
        setTimeout(function() { toast.fadeOut(300, function() { $(this).remove(); }); }, 3000);
    };

    // ===== NEWSLETTER =====
    $('#newsletterForm').on('submit', function(e) {
        e.preventDefault();
        showToast('success', 'Thank you for subscribing!');
        $(this).find('input').val('');
    });
});
