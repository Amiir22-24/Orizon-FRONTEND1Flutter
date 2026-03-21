<?php

/*
Updated API Routes with all controllers
*/

use Illuminate\Support\Facades\Route;

Route::middleware(['auth:api'])->group(function () {

    // Existing + new
    Route::prefix('properties')->group(function () {
        Route::get('/', 'PropertyController@index');
        // ... existing ...
    });

    Route::prefix('users')->group(function () {
        Route::get('/', 'UserController@index');
        Route::get('/{id}', 'UserController@show');
        Route::put('/{id}', 'UserController@update');
    });

    Route::prefix('admin')->middleware(['admin'])->group(function () {
        Route::post('/owners', 'AdminController@createOwner');
        Route::get('/users', 'AdminController@getUsers');
        Route::put('/users/{id}/status', 'AdminController@updateUserStatus');
        Route::get('/agents', 'AdminController@getAgents');
        // ... existing ...
    });

    // Profile
    Route::prefix('profiles')->group(function () {
        Route::put('/agent', 'ProfileController@updateAgent');
        Route::put('/owner', 'ProfileController@updateOwner');
    });

    // Profiles
    Route::prefix('profiles')->group(function () {
        Route::put('/agent', 'ProfileController@updateAgent');
        Route::put('/owner', 'ProfileController@updateOwner');
    });

    // Chat
    Route::prefix('chat')->group(function () {
        Route::get('/conversations', 'ChatController@index');
        Route::get('/conversations/{id}/messages', 'ChatController@messages');
        Route::post('/conversations/{id}/messages', 'ChatController@sendMessage');
    });

    // Notifications
    Route::prefix('notifications')->group(function () {
        Route::get('/', 'NotificationController@index');
        Route::get('/unread', 'NotificationController@unreadCount');
        Route::post('/{id}/read', 'NotificationController@markAsRead');
        Route::post('/read-all', 'NotificationController@markAllRead');
    });

    // Occupancy
    Route::prefix('occupancy')->group(function () {
        Route::get('/', 'OccupancyController@index');
        Route::post('/requests', 'OccupancyController@storeRequest');
        Route::post('/requests/{id}/approve', 'OccupancyController@approveRequest');
    });

    // Payments & Subscriptions
    Route::prefix('payments')->group(function () {
        Route::get('/', 'PaymentController@index');
        Route::post('/', 'PaymentController@store');
        Route::post('/verify', 'PaymentController@verify');
    });

    Route::prefix('subscriptions')->group(function () {
        Route::get('/plans', 'SubscriptionController@plans');
        Route::get('/', 'SubscriptionController@index');
        Route::post('/', 'SubscriptionController@store');
    });

    // Transactions
    Route::prefix('transactions')->group(function () {
        Route::get('/', 'TransactionController@index');
        Route::get('/{id}', 'TransactionController@show');
    });

    // Dashboard
    Route::prefix('dashboard')->group(function () {
        Route::get('/stats', 'DashboardController@stats');
    });

});

// Public auth remains
Route::post('/auth/login', 'AuthController@login');
Route::post('/auth/register', 'AuthController@register');

?>

