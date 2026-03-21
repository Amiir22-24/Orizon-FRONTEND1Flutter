<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Mail;
use Tymon\JWTAuth\Facades\JWTAuth;

class AuthController extends Controller
{
    /**
     * Login user and return JWT token
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'password' => 'required|string|min:6',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
                'error_type' => 'validation_error',
            ], 422);
        }

        $credentials = $request->only('email', 'password');

        // Check user status before attempting login
        $user = User::with('agentProfile')->where('email', $request->email)->first();
        
        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Email non trouvé dans notre système',
                'error_type' => 'email_not_found',
            ], 401);
        }

        // Vérification matricule pour agents
        if ($user->user_type === 'agent') {
            $inputMatricule = $request->input('matricule');
            if (!$inputMatricule || empty($user->agentProfile) || $inputMatricule !== $user->agentProfile->registration_number) {
                return response()->json([
                    'success' => false,
                    'message' => 'Matricule agent incorrect',
                    'error_type' => 'invalid_matricule',
                    'help' => 'Vérifiez votre matricule (AGT-YYYY-XXXXXX) envoyé par email.',
                ], 401);
            }
        }

        // Check if user is validated (except admins)
        if (!$user->is_admin && $user->status !== 'validated') {
            if ($user->status === 'pending') {
                return response()->json([
                    'success' => false,
                    'message' => 'Votre compte est en attente de validation par l\'administrateur.',
                    'error_type' => 'validation_pending',
                    'help' => 'Veuillez patienter pendant que votre compte est en cours de révision.',
                    'suggestion' => 'Vous recievrez une notification une fois votre compte validé.',
                ], 403);
            } elseif ($user->status === 'rejected') {
                return response()->json([
                    'success' => false,
                    'message' => 'Votre demande de validation a été rejetée.',
                    'error_type' => 'validation_rejected',
                    'help' => 'Votre compte ne peut pas être activé.',
                    'suggestion' => 'Veuillez contacter l\'administrateur pour plus d\'informations.',
                ], 403);
            }
        }

        // Attempt to login with JWT
        $token = JWTAuth::attempt($credentials);

        if ($token) {
            $user = Auth::user();
            
            // Envoyer email de confirmation de connexion
            return response()->json([
                'success' => true,
                'message' => 'Connexion réussie',
                'data' => [
                    'user' => $user->toArray(),
                    'token' => $token,
                    'token_type' => 'Bearer',
                ],
            ]);
        }

        return response()->json([
            'success' => false,
            'message' => 'Mot de passe incorrect',
            'error_type' => 'invalid_password',
        ], 401);
    }

    /**
     * Register a new user with AUTO-VALIDATION for agents and owners
     * Agents and owners are automatically validated upon registration
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'phone' => 'required|string|max:20',
            'password' => 'required|string|min:8|confirmed',
            'user_type' => 'required|string|in:user,agent,owner',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
                'error_type' => 'validation_error',
            ], 422);
        }

        // Check if email already exists
        $existingUser = User::where('email', $request->email)->first();
        if ($existingUser) {
            return response()->json([
                'success' => false,
                'message' => 'Cet email est déjà utilisé',
                'error_type' => 'email_exists',
            ], 422);
        }

        // Determine status based on user type
        // Agents and Owners are AUTO-VALIDATED upon registration
        $userType = $request->user_type;
        
        // BLOQUER self-register agents - admin only
        if ($userType === 'agent') {
            return response()->json([
                'success' => false,
                'message' => 'Les agents doivent être créés par l\'administrateur.',
                'error_type' => 'agent_registration_disabled',
                'suggestion' => 'Contactez l\'admin pour création de compte agent.',
            ], 403);
        }
        
        $status = 'validated'; // Default for owners
        
        // Regular users still need validation (optional - set to 'pending' if needed)
        if ($userType === 'user') {
            $status = 'pending'; // Regular users need admin validation
        }

        // Create user
        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'user_type' => $userType,
            'status' => $status,
            'is_active' => true,
        ]);

        $matricule = null;
        $registrationNumber = null;

        // Generate matricule for owners
        if ($userType === 'owner') {
            $year = date('Y');
            $sequence = str_pad(User::whereYear('created_at', $year)->count(), 6, '0', STR_PAD_LEFT);
            $matricule = "PROP-$year-$sequence";
            $user->update(['matricule' => $matricule]);
        }

        // Generate registration number for agents
        if ($userType === 'agent') {
            $year = date('Y');
            $sequence = str_pad(User::whereYear('created_at', $year)->count(), 6, '0', STR_PAD_LEFT);
            $registrationNumber = "AGT-$year-$sequence";
            $user->update(['registration_number' => $registrationNumber]);
        }

        // Add owner-specific fields if applicable
        if ($userType === 'owner' && $request->has('owner_type')) {
            $user->ownerProfile()->create([
                'owner_type' => $request->owner_type,
                'company_name' => $request->company_name ?? null,
            ]);
        }

        // Add agent-specific fields if applicable
        if ($userType === 'agent') {
            $user->agentProfile()->create([
                'registration_number' => $registrationNumber,
                'commission_rate' => 10.0, // Default commission rate
            ]);
        }

        // Send email with matricule for owners
        if ($userType === 'owner' && $matricule) {
            $this->sendOwnerRegistrationEmail($user, $matricule);
        }

        // Send email with registration number for agents
        if ($userType === 'agent' && $registrationNumber) {
            $this->sendAgentRegistrationEmail($user, $registrationNumber);
        }

        // Send confirmation email for regular users
        if ($userType === 'user') {
            $this->sendUserConfirmationEmail($user);
        }

        // Generate JWT token
        $token = JWTAuth::fromUser($user);

        // Determine message based on user type
        $message = 'Inscription réussie';
        if ($userType === 'agent' || $userType === 'owner') {
            $message = 'Inscription réussie - Votre compte est immédiatement validé et actif!';
        } else {
            $message = 'Inscription réussie - Votre compte est en attente de validation par l\'administrateur.';
        }

        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => [
                'user' => $user->toArray(),
                'token' => $token,
                'token_type' => 'Bearer',
                'auto_validated' => in_array($userType, ['agent', 'owner']),
            ],
        ], 201);
    }

    /**
     * Send registration email to owner with matricule
     */
    private function sendOwnerRegistrationEmail(User $user, string $matricule)
    {
        try {
            $subject = 'Votre matricule de propriétaire - ' . config('app.name', 'Ori');
            
            $body = "
            <html>
            <body style='font-family: Arial, sans-serif; padding: 20px;'>
                <h2 style='color: #1E88E5;'>Bienvenue sur " . config('app.name', 'Ori') . "!</h2>
                
                <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
                
                <p>Votre inscription en tant que propriétaire a été réussie. Votre compte est immédiatement actif et vous pouvez vous connecter dès maintenant.</p>
                
                <div style='background-color: #FFF3E0; border: 2px solid #FF9800; border-radius: 10px; padding: 20px; margin: 20px 0; text-align: center;'>
                    <h3 style='color: #E65100; margin: 0;'>Votre matricule de propriétaire</h3>
                    <p style='font-size: 32px; font-weight: bold; color: #FF9800; margin: 10px 0;'>{$matricule}</p>
                    <p style='color: #666; font-size: 12px;'>Conservez ce matricule, il vous sera demandé lors de la création de vos biens immobiliers.</p>
                </div>
                
                <h3>Comment utiliser votre matricule:</h3>
                <ul>
                    <li>Lors de la création d'une propriété, vous devrez fournir ce matricule</li>
                    <li>Ce numéro identifie de manière unique votre entreprise ou vous-même en tant que propriétaire</li>
                    <li>Conservez-le en lieu sûr</li>
                </ul>
                
                <p>Vous pouvez maintenant vous connecter et commencer à gérer vos propriétés.</p>
                
                <p>Cordialement,<br>L'équipe " . config('app.name', 'Ori') . "</p>
            </body>
            </html>
            ";

            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            // Log error but don't fail the registration
            \Log::error('Failed to send owner registration email: ' . $e->getMessage());
        }
    }

    /**
     * Send registration email to agent with registration number
     */
    private function sendAgentRegistrationEmail(User $user, string $registrationNumber)
    {
        try {
            $subject = 'Votre numéro d\'enregistrement - ' . config('app.name', 'Ori');
            
            $body = "
            <html>
            <body style='font-family: Arial, sans-serif; padding: 20px;'>
                <h2 style='color: #1E88E5;'>Bienvenue sur " . config('app.name', 'Ori') . "!</h2>
                
                <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
                
                <p>Votre inscription en tant qu'agent immobilier a été réussie. Votre compte est immédiatement actif et vous pouvez vous connecter dès maintenant.</p>
                
                <div style='background-color: #E3F2FD; border: 2px solid #2196F3; border-radius: 10px; padding: 20px; margin: 20px 0; text-align: center;'>
                    <h3 style='color: #1565C0; margin: 0;'>Votre numéro d'enregistrement</h3>
                    <p style='font-size: 32px; font-weight: bold; color: #2196F3; margin: 10px 0;'>{$registrationNumber}</p>
                </div>
                
                <p>Vous pouvez maintenant vous connecter et commencer à travailler en tant qu'agent immobilier.</p>
                
                <p>Cordialement,<br>L'équipe " . config('app.name', 'Ori') . "</p>
            </body>
            </html>
            ";

            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            // Log error but don't fail the registration
            \Log::error('Failed to send agent registration email: ' . $e->getMessage());
        }
    }

    /**
     * Send confirmation email for regular users (pending validation)
     */
    /**
     * Email confirmation connexion (privé)
     */
    private function sendLoginConfirmationEmail(User $user)
    {
        try {
            $subject = 'Connexion confirmée - ' . config('app.name', 'Ori');
            $body = "
            <h2 style='color: #1E88E5;'>Connexion réussie!</h2>
            <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
            <p>Vous venez de vous connecter à votre compte.</p>
            <p>Date: " . now()->format('d/m/Y H:i') . "</p>
            <p>IP: {$_SERVER['REMOTE_ADDR']}</p>
            ";
            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            \Log::error('Email confirmation login échoué: ' . $e->getMessage());
        }
    }

    private function sendUserConfirmationEmail(User $user)
    {
        try {
            $subject = 'Confirmation d\'inscription - ' . config('app.name', 'Ori');
            
            $body = "
            <html>
            <body style='font-family: Arial, sans-serif; padding: 20px;'>
                <h2 style='color: #1E88E5;'>Bienvenue sur " . config('app.name', 'Ori') . "!</h2>
                
                <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
                
                <p>Votre inscription a été enregistrée avec succès. Votre compte est en attente de validation par l'administrateur.</p>
                
                <div style='background-color: #FFF3E0; border: 2px solid #FF9800; border-radius: 10px; padding: 20px; margin: 20px 0;'>
                    <h3 style='color: #E65100; margin: 0;'>Prochaines étapes</h3>
                    <ul style='color: #666;'>
                        <li>Notre équipe va examiner votre demande</li>
                        <li>Vous recevrez une notification dès que votre compte sera validé</li>
                        <li>Une fois validé, vous pourrez vous connecter et accéder à tous nos services</li>
                    </ul>
                </div>
                
                <p>Nous vous remercions de votre patience et de votre confiance.</p>
                
                <p>Cordialement,<br>L'équipe " . config('app.name', 'Ori') . "</p>
            </body>
            </html>
            ";

            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            // Log error but don't fail the registration
            \Log::error('Failed to send user confirmation email: ' . $e->getMessage());
        }
    }

    /**
     * Get current user profile
     */
    public function me()
    {
        try {
            if (!$user = JWTAuth::parseToken()->authenticate()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Utilisateur non trouvé',
                ], 404);
            }

            return response()->json([
                'success' => true,
                'data' => $user->toArray(),
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Token invalide',
            ], 401);
        }
    }

    /**
     * Logout user (invalidate token)
     */
    public function logout()
    {
        try {
            JWTAuth::invalidate(JWTAuth::getToken());

            return response()->json([
                'success' => true,
                'message' => 'Déconnexion réussie',
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Erreur lors de la déconnexion',
            ], 500);
        }
    }

    /**
     * Refresh JWT token
     */
    public function refreshToken()
    {
        try {
            $token = JWTAuth::refresh(JWTAuth::getToken());

            return response()->json([
                'success' => true,
                'data' => [
                    'token' => $token,
                    'token_type' => 'Bearer',
                ],
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Impossible de rafraîchir le token',
            ], 401);
        }
    }

    /**
     * Update user profile
     */
    public function updateProfile(Request $request)
    {
        try {
            $user = JWTAuth::parseToken()->authenticate();

            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Utilisateur non trouvé',
                ], 404);
            }

            $validator = Validator::make($request->all(), [
                'first_name' => 'sometimes|string|max:255',
                'last_name' => 'sometimes|string|max:255',
                'phone' => 'sometimes|string|max:20',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation échouée',
                    'errors' => $validator->errors(),
                ], 422);
            }

            $user->update($request->only(['first_name', 'last_name', 'phone']));

            return response()->json([
                'success' => true,
                'message' => 'Profil mis à jour',
                'data' => $user->toArray(),
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Erreur lors de la mise à jour du profil',
            ], 500);
        }
    }

    /**
     * Change password
     */
    public function changePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:8|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            $user = JWTAuth::parseToken()->authenticate();

            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Utilisateur non trouvé',
                ], 404);
            }

            // Verify current password
            if (!Hash::check($request->current_password, $user->password)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Mot de passe actuel incorrect',
                ], 400);
            }

            // Update password
            $user->update([
                'password' => Hash::make($request->new_password),
            ]);

            // Invalidate all tokens (force re-login)
            // JWTAuth::invalidate(JWTAuth::getToken());

            return response()->json([
                'success' => true,
                'message' => 'Mot de passe modifié avec succès',
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Erreur lors du changement de mot de passe',
            ], 500);
        }
    }

    /**
     * Forgot password - Send reset link
     */
    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
            ], 422);
        }

        // In a real application, you would:
        // 1. Generate a reset token
        // 2. Send an email with the reset link
        // 3. Store the token in the database with expiration

        // For now, we'll just return a success message
        return response()->json([
            'success' => true,
            'message' => 'Un email de réinitialisation a été envoyé à votre adresse email.',
        ]);
    }
}