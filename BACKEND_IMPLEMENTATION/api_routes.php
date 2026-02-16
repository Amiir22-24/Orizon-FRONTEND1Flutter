<?php

/*
|--------------------------------------------------------------------------
| API Routes - ORIZON Property Management
|--------------------------------------------------------------------------
*/

use Illuminate\Support\Facades\Route;

Route::middleware(['auth:api'])->group(function () {

    // PROPERTY ROUTES
    Route::prefix('properties')->group(function () {
        Route::get('/', 'PropertyController@index');
        Route::get('/search', 'PropertyController@search');
        Route::get('/featured', 'PropertyController@featured');
        Route::get('/{id}', 'PropertyController@show');
        Route::post('/', 'PropertyController@store');
        Route::put('/{id}', 'PropertyController@update');
        Route::delete('/{id}', 'PropertyController@destroy');
        Route::post('/{id}/occupy', 'PropertyController@occupy');
        Route::post('/{id}/inquiry', 'PropertyController@createInquiry');
    });

    // ADMIN PROPERTY ROUTES (Admin uniquement)
    Route::prefix('admin/properties')->middleware(['admin'])->group(function () {
        Route::get('/', 'AdminController@getAllProperties');
        Route::get('/{id}', 'AdminController@getPropertyDetail');
        Route::post('/{id}/reject', 'AdminController@rejectProperty');
        Route::get('/new/list', 'AdminController@getNewProperties');
        Route::get('/rejected/list', 'AdminController@getRejectedProperties');
        Route::get('/dashboard/stats', 'AdminController@dashboard');
        Route::get('/notifications', 'AdminController@getPropertyNotifications');
    });

    // AUTH ROUTES
    Route::prefix('auth')->group(function () {
        Route::get('/user', 'AuthController@me');
        Route::post('/logout', 'AuthController@logout');
        Route::post('/refresh', 'AuthController@refreshToken');
        Route::put('/profile', 'AuthController@updateProfile');
        Route::post('/change-password', 'AuthController@changePassword');
    });

    // PASSWORD RESET
    Route::prefix('password')->group(function () {
        Route::post('/reset', 'AuthController@forgotPassword');
        Route::post('/reset/confirm', 'AuthController@resetPassword');
    });

    // USER ROUTES
    Route::prefix('users')->group(function () {
        Route::get('/', 'UserController@index');
        Route::get('/{id}', 'UserController@show');
        Route::put('/{id}', 'UserController@update');
    });

    // ADMIN VALIDATION ROUTES
    Route::prefix('admin')->middleware(['admin'])->group(function () {
        Route::get('/pending-validations', 'AdminController@getPendingValidations');
        Route::post('/agents/{id}/validate', 'AdminController@validateAgent');
        Route::post('/agents/{id}/reject', 'AdminController@rejectAgent');
        Route::post('/owners/{id}/validate', 'AdminController@validateOwner');
        Route::post('/owners/{id}/reject', 'AdminController@rejectOwner');
        Route::get('/withdrawals', 'AdminController@getWithdrawals');
        Route::post('/withdrawals/{id}/approve', 'AdminController@approveWithdrawal');
        Route::post('/withdrawals/{id}/reject', 'AdminController@rejectWithdrawal');
    });

    // CHAT ROUTES
    Route::prefix('conversations')->group(function () {
        Route::get('/', 'ChatController@index');
        Route::post('/', 'ChatController@store');
        Route::get('/{id}', 'ChatController@show');
        Route::post('/{id}/messages', 'ChatController@sendMessage');
        Route::get('/{id}/messages', 'ChatController@getMessages');
    });

    // NOTIFICATION ROUTES
    Route::prefix('notifications')->group(function () {
        Route::get('/', 'NotificationController@index');
        Route::get('/unread', 'NotificationController@unread');
        Route::post('/{id}/read', 'NotificationController@markAsRead');
        Route::post('/read-all', 'NotificationController@markAllAsRead');
    });

    // PAYMENT ROUTES
    Route::prefix('payments')->group(function () {
        Route::get('/', 'PaymentController@index');
        Route::get('/{id}', 'PaymentController@show');
        Route::post('/', 'PaymentController@store');
        Route::post('/mobile-money/initiate', 'PaymentController@initiateMobileMoney');
        Route::post('/mobile-money/verify', 'PaymentController@verifyPayment');
    });

    // SUBSCRIPTION ROUTES
    Route::prefix('subscriptions')->group(function () {
        Route::get('/', 'SubscriptionController@index');
        Route::get('/plans', 'SubscriptionController@getPlans');
        Route::post('/', 'SubscriptionController@store');
        Route::post('/{id}/renew', 'SubscriptionController@renew');
    });

    // CONTRACT ROUTES
    Route::prefix('contracts')->group(function () {
        Route::get('/', 'ContractController@index');
        Route::get('/{id}', 'ContractController@show');
        Route::post('/', 'ContractController@store');
        Route::post('/{id}/sign', 'ContractController@sign');
        Route::get('/{id}/download', 'ContractController@download');
    });

    // DASHBOARD ROUTES
    Route::prefix('dashboard')->group(function () {
        Route::get('/admin', 'DashboardController@admin');
        Route::get('/agent', 'DashboardController@agent');
        Route::get('/owner', 'DashboardController@owner');
    });
});

// AUTH PUBLICS
Route::post('/auth/login', 'AuthController@login');
Route::post('/auth/register', 'AuthController@register');

