# 🔥 Advanced Workflows - نماذج إضافية متقدمة

## 📋 محتوى هذا الملف:
1. [WhatsApp Bot Integration](#1-whatsapp-integration)
2. [Kitchen Display System](#2-kitchen-display)
3. [Admin Panel Web Interface](#3-admin-panel)
4. [SMS Notifications](#4-sms-notifications)
5. [Advanced Analytics Dashboard](#5-analytics-dashboard)
6. [Inventory Management](#6-inventory-management)
7. [Customer CRM System](#7-crm-system)

---

## 1️⃣ WhatsApp Integration

### طريقة التكامل مع WhatsApp (مجاناً):

#### أ. باستخدام Twilio Sandbox (للتطوير):

```javascript
// n8n Webhook node
{
  "httpMethod": "POST",
  "path": "/webhook/whatsapp",
  "responseMode": "responseNode",
  "options": {}
}

// Parse WhatsApp Message
{
  "code": `
    const from = $input.item.json.body.From; // whatsapp:+201234567890
    const phoneNumber = from.replace('whatsapp:', '');
    const message = $input.item.json.body.Body;
    const messageId = $input.item.json.body.MessageSid;
    
    return {
      json: {
        platform: 'whatsapp',
        phoneNumber: phoneNumber,
        message: message,
        messageId: messageId,
        timestamp: new Date().toISOString()
      }
    };
  `
}

// Send WhatsApp Reply via Twilio
{
  "authentication": "genericCredentialType",
  "genericAuthType": "httpBasicAuth",
  "method": "POST",
  "url": "https://api.twilio.com/2010-04-01/Accounts/{{ $env.TWILIO_ACCOUNT_SID }}/Messages.json",
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "From",
        "value": "whatsapp:+14155238886"
      },
      {
        "name": "To",
        "value": "={{ 'whatsapp:' + $json.phoneNumber }}"
      },
      {
        "name": "Body",
        "value": "={{ $json.replyMessage }}"
      }
    ]
  }
}
```

#### ب. باستخدام WATI (مجاني حتى 1000 رسالة/شهر):

```javascript
// WATI Webhook Trigger
{
  "httpMethod": "POST",
  "path": "/webhook/wati",
  "responseMode": "lastNode"
}

// Parse WATI Webhook
{
  "code": `
    const data = $input.item.json.body;
    
    return {
      json: {
        platform: 'whatsapp',
        phoneNumber: data.waId,
        message: data.text,
        messageId: data.id,
        userName: data.senderName,
        timestamp: data.created
      }
    };
  `
}

// Send WhatsApp via WATI API
{
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "method": "POST",
  "url": "https://live-server-xxxxx.wati.io/api/v1/sendSessionMessage/{{ $json.phoneNumber }}",
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "messageText",
        "value": "={{ $json.replyMessage }}"
      }
    ]
  }
}
```

### مثال كامل لـ WhatsApp Order Flow:

```javascript
// WhatsApp Menu Display
{
  "code": `
    const menuText = \`
🍽️ *قائمة مطعمنا*

🥗 *المقبلات*
1. سلطة سيزر - 45 ج
2. حمص بالطحينة - 30 ج

🍕 *البيتزا*
3. مارجريتا - 85 ج
4. بيبروني - 95 ج

🍔 *البرجر*
5. كلاسيك برجر - 70 ج
6. تشيز برجر - 80 ج

للطلب، أرسل رقم الصنف والكمية
مثال: 3 x 2 (بيتزا مارجريتا عدد 2)
    \`;
    
    return { json: { replyMessage: menuText } };
  `
}
```

---

## 2️⃣ Kitchen Display System (شاشة المطبخ)

### HTML + WebSocket للعرض الحي:

```html
<!DOCTYPE html>
<html dir="rtl" lang="ar">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🍳 شاشة المطبخ</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Cairo', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
        }
        .header {
            text-align: center;
            font-size: 48px;
            margin-bottom: 30px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        .orders-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 20px;
        }
        .order-card {
            background: rgba(255,255,255,0.95);
            color: #333;
            border-radius: 15px;
            padding: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            animation: slideIn 0.5s ease;
        }
        @keyframes slideIn {
            from { transform: translateY(-20px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 2px solid #667eea;
        }
        .order-number {
            font-size: 28px;
            font-weight: bold;
            color: #667eea;
        }
        .order-time {
            font-size: 24px;
            color: #e74c3c;
            font-weight: bold;
        }
        .order-items {
            margin: 15px 0;
        }
        .item {
            display: flex;
            justify-content: space-between;
            padding: 10px;
            margin: 5px 0;
            background: #f8f9fa;
            border-radius: 8px;
        }
        .item-name {
            font-size: 18px;
            font-weight: 600;
        }
        .item-qty {
            font-size: 18px;
            color: #667eea;
            font-weight: bold;
        }
        .special-note {
            background: #fff3cd;
            color: #856404;
            padding: 10px;
            border-radius: 8px;
            margin: 10px 0;
            font-size: 14px;
        }
        .order-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin-top: 15px;
        }
        .btn {
            padding: 15px;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s;
        }
        .btn-ready {
            background: #27ae60;
            color: white;
        }
        .btn-ready:hover {
            background: #229954;
            transform: scale(1.05);
        }
        .btn-cancel {
            background: #e74c3c;
            color: white;
        }
        .btn-cancel:hover {
            background: #c0392b;
            transform: scale(1.05);
        }
        .status-badge {
            display: inline-block;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: bold;
        }
        .status-pending { background: #f39c12; color: white; }
        .status-preparing { background: #3498db; color: white; }
        .status-ready { background: #27ae60; color: white; }
        .sound-alert {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-size: 100px;
            animation: pulse 1s infinite;
            display: none;
        }
        @keyframes pulse {
            0%, 100% { transform: translate(-50%, -50%) scale(1); }
            50% { transform: translate(-50%, -50%) scale(1.2); }
        }
    </style>
</head>
<body>
    <div class="header">
        🍳 شاشة المطبخ
        <div style="font-size: 24px; margin-top: 10px;">
            <span id="current-time"></span>
        </div>
    </div>
    
    <div class="orders-grid" id="ordersGrid"></div>
    
    <div class="sound-alert" id="soundAlert">🔔</div>
    
    <audio id="notificationSound" src="notification.mp3" preload="auto"></audio>
    
    <script>
        // Update time
        function updateTime() {
            const now = new Date();
            document.getElementById('current-time').textContent = 
                now.toLocaleString('ar-EG', { 
                    weekday: 'long', 
                    year: 'numeric', 
                    month: 'long', 
                    day: 'numeric',
                    hour: '2-digit',
                    minute: '2-digit',
                    second: '2-digit'
                });
        }
        setInterval(updateTime, 1000);
        updateTime();
        
        // Fetch orders from Supabase
        async function fetchOrders() {
            try {
                const response = await fetch(
                    '{{ $env.SUPABASE_URL }}/rest/v1/rpc/get_kitchen_orders',
                    {
                        headers: {
                            'apikey': '{{ $env.SUPABASE_ANON_KEY }}',
                            'Authorization': 'Bearer {{ $env.SUPABASE_ANON_KEY }}'
                        }
                    }
                );
                const orders = await response.json();
                displayOrders(orders);
            } catch (error) {
                console.error('Error fetching orders:', error);
            }
        }
        
        function displayOrders(orders) {
            const grid = document.getElementById('ordersGrid');
            
            if (orders.length === 0) {
                grid.innerHTML = `
                    <div style="grid-column: 1/-1; text-align: center; font-size: 36px; padding: 50px;">
                        ✅ كل الطلبات جاهزة!
                    </div>
                `;
                return;
            }
            
            grid.innerHTML = orders.map(order => `
                <div class="order-card" id="order-${order.id}">
                    <div class="order-header">
                        <div class="order-number">🧾 ${order.order_number}</div>
                        <div class="order-time">${getElapsedTime(order.created_at)}</div>
                    </div>
                    
                    <div class="status-badge status-${order.status}">
                        ${getStatusText(order.status)}
                    </div>
                    
                    <div class="order-items">
                        ${order.items.map(item => `
                            <div class="item">
                                <span class="item-name">${item.name}</span>
                                <span class="item-qty">x${item.quantity}</span>
                            </div>
                        `).join('')}
                    </div>
                    
                    ${order.special_instructions ? `
                        <div class="special-note">
                            📝 ${order.special_instructions}
                        </div>
                    ` : ''}
                    
                    <div class="order-actions">
                        <button class="btn btn-ready" onclick="markReady('${order.id}')">
                            ✅ جاهز
                        </button>
                        <button class="btn btn-cancel" onclick="cancelOrder('${order.id}')">
                            ❌ إلغاء
                        </button>
                    </div>
                </div>
            `).join('');
        }
        
        function getElapsedTime(createdAt) {
            const now = new Date();
            const created = new Date(createdAt);
            const diff = Math.floor((now - created) / 1000 / 60);
            return `${diff} دقيقة`;
        }
        
        function getStatusText(status) {
            const texts = {
                'pending': 'جديد',
                'confirmed': 'مؤكد',
                'preparing': 'قيد التحضير',
                'ready': 'جاهز'
            };
            return texts[status] || status;
        }
        
        async function markReady(orderId) {
            try {
                await fetch(
                    '{{ $env.SUPABASE_URL }}/rest/v1/orders?id=eq.' + orderId,
                    {
                        method: 'PATCH',
                        headers: {
                            'apikey': '{{ $env.SUPABASE_ANON_KEY }}',
                            'Authorization': 'Bearer {{ $env.SUPABASE_ANON_KEY }}',
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            status: 'ready',
                            ready_at: new Date().toISOString()
                        })
                    }
                );
                
                // Animate removal
                const card = document.getElementById('order-' + orderId);
                card.style.animation = 'slideOut 0.5s ease';
                setTimeout(() => fetchOrders(), 500);
                
                // Play sound
                document.getElementById('notificationSound').play();
            } catch (error) {
                console.error('Error marking order ready:', error);
            }
        }
        
        async function cancelOrder(orderId) {
            if (!confirm('هل أنت متأكد من إلغاء هذا الطلب؟')) return;
            
            try {
                await fetch(
                    '{{ $env.SUPABASE_URL }}/rest/v1/orders?id=eq.' + orderId,
                    {
                        method: 'PATCH',
                        headers: {
                            'apikey': '{{ $env.SUPABASE_ANON_KEY }}',
                            'Authorization': 'Bearer {{ $env.SUPABASE_ANON_KEY }}',
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            status: 'cancelled',
                            cancelled_at: new Date().toISOString(),
                            cancelled_by: 'kitchen'
                        })
                    }
                );
                
                fetchOrders();
            } catch (error) {
                console.error('Error cancelling order:', error);
            }
        }
        
        // Check for new orders
        let lastOrderCount = 0;
        setInterval(async () => {
            await fetchOrders();
            
            // Show alert for new orders
            const currentCount = document.querySelectorAll('.order-card').length;
            if (currentCount > lastOrderCount) {
                const alert = document.getElementById('soundAlert');
                alert.style.display = 'block';
                document.getElementById('notificationSound').play();
                setTimeout(() => alert.style.display = 'none', 2000);
            }
            lastOrderCount = currentCount;
        }, 10000); // Check every 10 seconds
        
        // Initial load
        fetchOrders();
    </script>
</body>
</html>
```

### SQL Function للمطبخ:

```sql
-- Get kitchen orders
CREATE OR REPLACE FUNCTION get_kitchen_orders()
RETURNS TABLE (
    id UUID,
    order_number VARCHAR,
    status VARCHAR,
    created_at TIMESTAMP,
    special_instructions TEXT,
    items JSONB
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        o.id,
        o.order_number,
        o.status,
        o.created_at,
        o.special_instructions,
        jsonb_agg(
            jsonb_build_object(
                'name', oi.menu_item_name,
                'quantity', oi.quantity,
                'instructions', oi.special_instructions
            )
        ) as items
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    WHERE o.status IN ('confirmed', 'preparing')
    GROUP BY o.id, o.order_number, o.status, o.created_at, o.special_instructions
    ORDER BY o.created_at ASC;
END;
$$ LANGUAGE plpgsql;
```

---

## 3️⃣ Admin Panel (React Interface)

### بناء لوحة تحكم ويب كاملة:

```javascript
// n8n Workflow: Serve Admin Panel
{
  "name": "Admin Panel API",
  "nodes": [
    {
      "parameters": {
        "httpMethod": "GET",
        "path": "/admin",
        "responseMode": "responseNode"
      },
      "type": "n8n-nodes-base.webhook",
      "name": "Admin Page Webhook"
    },
    {
      "parameters": {
        "respondWith": "text",
        "responseBody": "={{ $json.adminHTML }}"
      },
      "type": "n8n-nodes-base.respondToWebhook",
      "name": "Return HTML"
    }
  ]
}

// Admin HTML content (simplified)
const adminHTML = `
<!DOCTYPE html>
<html dir="rtl">
<head>
    <meta charset="UTF-8">
    <title>لوحة التحكم - إدارة المطعم</title>
    <script src="https://cdn.jsdelivr.net/npm/vue@3"></script>
    <script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>
    <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-100">
    <div id="app" class="container mx-auto p-6">
        <h1 class="text-4xl font-bold mb-6">🍽️ لوحة التحكم</h1>
        
        <!-- Stats Cards -->
        <div class="grid grid-cols-4 gap-4 mb-6">
            <div class="bg-white p-6 rounded-lg shadow">
                <div class="text-3xl font-bold text-blue-600">{{ stats.todayOrders }}</div>
                <div class="text-gray-600">طلبات اليوم</div>
            </div>
            <div class="bg-white p-6 rounded-lg shadow">
                <div class="text-3xl font-bold text-green-600">{{ stats.todayRevenue }} ج</div>
                <div class="text-gray-600">إيرادات اليوم</div>
            </div>
            <div class="bg-white p-6 rounded-lg shadow">
                <div class="text-3xl font-bold text-yellow-600">{{ stats.activeOrders }}</div>
                <div class="text-gray-600">طلبات نشطة</div>
            </div>
            <div class="bg-white p-6 rounded-lg shadow">
                <div class="text-3xl font-bold text-purple-600">{{ stats.avgRating }}/5</div>
                <div class="text-gray-600">متوسط التقييم</div>
            </div>
        </div>
        
        <!-- Tabs -->
        <div class="bg-white rounded-lg shadow mb-6">
            <div class="flex border-b">
                <button 
                    v-for="tab in tabs" 
                    :key="tab.id"
                    @click="currentTab = tab.id"
                    :class="['px-6 py-3 font-semibold', currentTab === tab.id ? 'border-b-2 border-blue-600 text-blue-600' : 'text-gray-600']"
                >
                    {{ tab.name }}
                </button>
            </div>
            
            <!-- Active Orders Tab -->
            <div v-if="currentTab === 'orders'" class="p-6">
                <h2 class="text-2xl font-bold mb-4">الطلبات النشطة</h2>
                <div class="space-y-4">
                    <div v-for="order in activeOrders" :key="order.id" class="border rounded-lg p-4">
                        <div class="flex justify-between items-start">
                            <div>
                                <div class="text-xl font-bold">{{ order.order_number }}</div>
                                <div class="text-gray-600">{{ order.customer_name }} - {{ order.phone }}</div>
                                <div class="text-sm text-gray-500">{{ order.delivery_address }}</div>
                            </div>
                            <div class="text-right">
                                <div class="text-2xl font-bold text-green-600">{{ order.final_amount }} ج</div>
                                <div class="text-sm">{{ order.created_at }}</div>
                            </div>
                        </div>
                        
                        <div class="mt-4">
                            <select 
                                v-model="order.status" 
                                @change="updateOrderStatus(order.id, order.status)"
                                class="border rounded px-4 py-2"
                            >
                                <option value="pending">في الانتظار</option>
                                <option value="confirmed">مؤكد</option>
                                <option value="preparing">قيد التحضير</option>
                                <option value="ready">جاهز</option>
                                <option value="delivering">قيد التوصيل</option>
                                <option value="delivered">تم التوصيل</option>
                            </select>
                            
                            <button 
                                @click="cancelOrder(order.id)"
                                class="bg-red-500 text-white px-4 py-2 rounded mr-2"
                            >
                                إلغاء
                            </button>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Menu Management Tab -->
            <div v-if="currentTab === 'menu'" class="p-6">
                <h2 class="text-2xl font-bold mb-4">إدارة القائمة</h2>
                <button @click="showAddItem = true" class="bg-blue-500 text-white px-4 py-2 rounded mb-4">
                    ➕ إضافة صنف جديد
                </button>
                
                <div class="grid grid-cols-3 gap-4">
                    <div v-for="item in menuItems" :key="item.id" class="border rounded-lg p-4">
                        <img :src="item.image_url" class="w-full h-48 object-cover rounded mb-2">
                        <div class="font-bold">{{ item.name_ar }}</div>
                        <div class="text-gray-600">{{ item.price }} ج</div>
                        <div class="flex gap-2 mt-2">
                            <button @click="editItem(item)" class="bg-yellow-500 text-white px-2 py-1 rounded text-sm">
                                تعديل
                            </button>
                            <button @click="toggleAvailability(item)" class="bg-gray-500 text-white px-2 py-1 rounded text-sm">
                                {{ item.is_available ? 'إيقاف' : 'تفعيل' }}
                            </button>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Analytics Tab -->
            <div v-if="currentTab === 'analytics'" class="p-6">
                <h2 class="text-2xl font-bold mb-4">التقارير والإحصائيات</h2>
                <canvas id="salesChart"></canvas>
            </div>
        </div>
    </div>
    
    <script>
        const { createApp } = Vue;
        
        createApp({
            data() {
                return {
                    currentTab: 'orders',
                    tabs: [
                        { id: 'orders', name: 'الطلبات' },
                        { id: 'menu', name: 'القائمة' },
                        { id: 'analytics', name: 'التقارير' },
                        { id: 'settings', name: 'الإعدادات' }
                    ],
                    stats: {
                        todayOrders: 0,
                        todayRevenue: 0,
                        activeOrders: 0,
                        avgRating: 0
                    },
                    activeOrders: [],
                    menuItems: [],
                    showAddItem: false
                }
            },
            mounted() {
                this.fetchStats();
                this.fetchOrders();
                this.fetchMenu();
                
                // Auto-refresh
                setInterval(() => {
                    this.fetchStats();
                    this.fetchOrders();
                }, 30000); // Every 30 seconds
            },
            methods: {
                async fetchStats() {
                    const res = await axios.get('${SUPABASE_URL}/rest/v1/rpc/get_dashboard_stats', {
                        headers: {
                            'apikey': '${SUPABASE_ANON_KEY}'
                        }
                    });
                    this.stats = res.data;
                },
                async fetchOrders() {
                    const res = await axios.get('${SUPABASE_URL}/rest/v1/active_orders_view', {
                        headers: {
                            'apikey': '${SUPABASE_ANON_KEY}'
                        }
                    });
                    this.activeOrders = res.data;
                },
                async fetchMenu() {
                    const res = await axios.get('${SUPABASE_URL}/rest/v1/menu_items', {
                        headers: {
                            'apikey': '${SUPABASE_ANON_KEY}'
                        }
                    });
                    this.menuItems = res.data;
                },
                async updateOrderStatus(orderId, newStatus) {
                    await axios.patch(
                        \`${SUPABASE_URL}/rest/v1/orders?id=eq.\${orderId}\`,
                        { status: newStatus },
                        {
                            headers: {
                                'apikey': '${SUPABASE_ANON_KEY}',
                                'Content-Type': 'application/json'
                            }
                        }
                    );
                    alert('تم تحديث الحالة بنجاح');
                },
                async cancelOrder(orderId) {
                    if (!confirm('هل أنت متأكد من إلغاء هذا الطلب؟')) return;
                    
                    const reason = prompt('سبب الإلغاء:');
                    await axios.patch(
                        \`${SUPABASE_URL}/rest/v1/orders?id=eq.\${orderId}\`,
                        { 
                            status: 'cancelled',
                            cancellation_reason: reason,
                            cancelled_by: 'admin'
                        },
                        {
                            headers: {
                                'apikey': '${SUPABASE_ANON_KEY}',
                                'Content-Type': 'application/json'
                            }
                        }
                    );
                    this.fetchOrders();
                },
                async toggleAvailability(item) {
                    await axios.patch(
                        \`${SUPABASE_URL}/rest/v1/menu_items?id=eq.\${item.id}\`,
                        { is_available: !item.is_available },
                        {
                            headers: {
                                'apikey': '${SUPABASE_ANON_KEY}',
                                'Content-Type': 'application/json'
                            }
                        }
                    );
                    this.fetchMenu();
                }
            }
        }).mount('#app');
    </script>
</body>
</html>
`;
```

---

## 4️⃣ SMS Notifications (مجاناً)

### استخدام Twilio Free Trial:

```javascript
// n8n workflow node
{
  "authentication": "genericCredentialType",
  "genericAuthType": "httpBasicAuth",
  "method": "POST",
  "url": "https://api.twilio.com/2010-04-01/Accounts/{{ $env.TWILIO_ACCOUNT_SID }}/Messages.json",
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "From",
        "value": "{{ $env.TWILIO_PHONE_NUMBER }}"
      },
      {
        "name": "To",
        "value": "={{ $json.customerPhone }}"
      },
      {
        "name": "Body",
        "value": "={{ $json.smsMessage }}"
      }
    ]
  }
}

// SMS Message Templates
const smsTemplates = {
  orderConfirmed: (orderNumber, estimatedTime) => 
    `✅ تم تأكيد طلبك #${orderNumber}\nالوقت المتوقع: ${estimatedTime} دقيقة\nشكراً لك! 🍽️`,
  
  orderReady: (orderNumber) =>
    `🎉 طلبك #${orderNumber} جاهز!\nسيصل إليك قريباً`,
  
  orderDelivering: (orderNumber, driverName, driverPhone) =>
    `🚗 طلبك #${orderNumber} في الطريق!\nالسائق: ${driverName}\nهاتف: ${driverPhone}`,
  
  orderDelivered: (orderNumber) =>
    `✅ تم توصيل طلبك #${orderNumber}\nنتمنى أن تستمتع بوجبتك!\nقيّم تجربتك: [رابط]`
};
```

---

## 5️⃣ Advanced Analytics (Grafana + Supabase)

### إعداد لوحة Grafana:

```sql
-- Create analytics views
CREATE MATERIALIZED VIEW hourly_sales AS
SELECT 
    DATE_TRUNC('hour', created_at) as hour,
    COUNT(*) as order_count,
    SUM(final_amount) as revenue,
    AVG(final_amount) as avg_order_value
FROM orders
WHERE status = 'delivered'
GROUP BY DATE_TRUNC('hour', created_at)
ORDER BY hour DESC;

-- Refresh hourly
CREATE OR REPLACE FUNCTION refresh_analytics()
RETURNS void AS $$
BEGIN
    REFRESH MATERIALIZED VIEW hourly_sales;
    REFRESH MATERIALIZED VIEW daily_stats;
END;
$$ LANGUAGE plpgsql;
```

### n8n Cron لتحديث الإحصائيات:

```javascript
{
  "schedule": "0 */1 * * *", // Every hour
  "type": "n8n-nodes-base.scheduleTrigger",
  "executeOnce": false
}

// Then call:
{
  "method": "POST",
  "url": "{{ $env.SUPABASE_URL }}/rest/v1/rpc/refresh_analytics",
  "headers": {
    "apikey": "{{ $env.SUPABASE_ANON_KEY }}"
  }
}
```

---

## 6️⃣ Inventory Management (إدارة المخزون)

```sql
-- Inventory tables
CREATE TABLE inventory_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(200) NOT NULL,
    unit VARCHAR(50) NOT NULL, -- kg, liter, piece
    current_stock DECIMAL(10,2) NOT NULL,
    min_stock DECIMAL(10,2) NOT NULL,
    max_stock DECIMAL(10,2) NOT NULL,
    unit_cost DECIMAL(10,2),
    supplier VARCHAR(200),
    last_restock TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE recipe_ingredients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    menu_item_id UUID REFERENCES menu_items(id),
    inventory_item_id UUID REFERENCES inventory_items(id),
    quantity_needed DECIMAL(10,2) NOT NULL
);

-- Auto-deduct inventory on order
CREATE OR REPLACE FUNCTION deduct_inventory()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'delivered' AND OLD.status != 'delivered' THEN
        UPDATE inventory_items i
        SET current_stock = current_stock - (ri.quantity_needed * oi.quantity)
        FROM order_items oi
        JOIN recipe_ingredients ri ON oi.menu_item_id = ri.menu_item_id
        WHERE oi.order_id = NEW.id
        AND i.id = ri.inventory_item_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_deduct_inventory
AFTER UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION deduct_inventory();

-- Low stock alerts
CREATE OR REPLACE FUNCTION check_low_stock()
RETURNS TABLE (
    item_name VARCHAR,
    current_stock DECIMAL,
    min_stock DECIMAL,
    needed DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        name,
        current_stock,
        min_stock,
        min_stock - current_stock as needed
    FROM inventory_items
    WHERE current_stock < min_stock;
END;
$$ LANGUAGE plpgsql;
```

### n8n Workflow للتنبيهات:

```javascript
// Daily Inventory Check
{
  "schedule": "0 8 * * *", // Every day at 8 AM
  "trigger": "scheduleTrigger"
}

// Check low stock
{
  "method": "POST",
  "url": "{{ $env.SUPABASE_URL }}/rest/v1/rpc/check_low_stock"
}

// Send alert if needed
{
  "code": `
    const lowStockItems = $input.all();
    if (lowStockItems.length > 0) {
      let message = '⚠️ تنبيه مخزون منخفض:\\n\\n';
      lowStockItems.forEach(item => {
        message += \`\${item.item_name}: \${item.current_stock} \${item.unit} (يحتاج \${item.needed})\n\`;
      });
      return { json: { alertMessage: message } };
    }
    return { json: { skip: true } };
  `
}
```

---

## 7️⃣ Customer CRM System

```sql
-- Customer segmentation
CREATE TABLE customer_segments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    segment VARCHAR(50) NOT NULL, -- vip, regular, new, inactive
    last_order_date TIMESTAMP,
    avg_order_value DECIMAL(10,2),
    order_frequency INTEGER, -- days between orders
    lifetime_value DECIMAL(10,2),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Auto-segment customers
CREATE OR REPLACE FUNCTION segment_customers()
RETURNS void AS $$
BEGIN
    INSERT INTO customer_segments (user_id, segment, last_order_date, avg_order_value, order_frequency, lifetime_value)
    SELECT 
        u.id,
        CASE 
            WHEN u.total_spent > 1000 THEN 'vip'
            WHEN u.total_orders > 10 THEN 'regular'
            WHEN u.total_orders <= 2 THEN 'new'
            WHEN (NOW() - MAX(o.created_at)) > INTERVAL '30 days' THEN 'inactive'
            ELSE 'regular'
        END as segment,
        MAX(o.created_at) as last_order_date,
        AVG(o.final_amount) as avg_order_value,
        EXTRACT(DAY FROM (MAX(o.created_at) - MIN(o.created_at))) / NULLIF(COUNT(*) - 1, 0) as order_frequency,
        u.total_spent as lifetime_value
    FROM users u
    LEFT JOIN orders o ON u.id = o.user_id
    WHERE o.status = 'delivered'
    GROUP BY u.id, u.total_spent, u.total_orders
    ON CONFLICT (user_id) DO UPDATE SET
        segment = EXCLUDED.segment,
        last_order_date = EXCLUDED.last_order_date,
        avg_order_value = EXCLUDED.avg_order_value,
        order_frequency = EXCLUDED.order_frequency,
        lifetime_value = EXCLUDED.lifetime_value,
        updated_at = NOW();
END;
$$ LANGUAGE plpgsql;
```

### Targeted Campaigns:

```javascript
// n8n Workflow: Weekly VIP Campaign
{
  "schedule": "0 10 * * 1", // Every Monday 10 AM
  "trigger": "scheduleTrigger"
}

// Get VIP customers
{
  "method": "GET",
  "url": "{{ $env.SUPABASE_URL }}/rest/v1/customer_segments?segment=eq.vip"
}

// Send personalized offer
{
  "code": `
    const vipCustomers = $input.all();
    return vipCustomers.map(customer => ({
      json: {
        telegram_id: customer.user_telegram_id,
        message: \`
🌟 عزيزنا العميل المميز!

نشكرك على ولائك ❤️

عرض خاص لك:
🎁 خصم 25% على طلبك القادم
📅 صالح حتى نهاية الأسبوع

استخدم كود: VIP25

نتطلع لخدمتك! 🍽️
        \`
      }
    }));
  `
}
```

---

## 📚 ملاحظات نهائية:

### أفضل الممارسات:
1. **الأمان**: لا تضع API Keys في الكود، استخدم Environment Variables
2. **التخزين المؤقت**: استخدم Redis لتسريع الاستعلامات المتكررة
3. **النسخ الاحتياطي**: جدولة backup يومي للـ Supabase
4. **المراقبة**: استخدم Sentry أو LogRocket لتتبع الأخطاء
5. **الاختبار**: اختبر كل workflow قبل الإطلاق للعملاء

### الموارد:
- [Twilio Docs](https://www.twilio.com/docs)
- [WATI API](https://docs.wati.io)
- [Grafana Setup](https://grafana.com/docs)
- [Vue.js Guide](https://vuejs.org/guide)

---

**🎉 الآن لديك نظام مطاعم احترافي كامل ومجاني تماماً!**
