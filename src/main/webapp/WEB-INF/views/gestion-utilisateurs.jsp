
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.assurance.model.Utilisateur" %>
<%@ page import="com.assurance.model.Role" %>

<%!
    // Eviter l'injection de HTML dans les donnees affichees
    public String afficher(String texte) {
        if (texte == null) return "";
        return texte.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String ctx = request.getContextPath();

    @SuppressWarnings("unchecked")
    List<Utilisateur> utilisateurs =
        (List<Utilisateur>) request.getAttribute("utilisateurs");

    Utilisateur utilisateurAModifier =
        (Utilisateur) request.getAttribute("utilisateurAModifier");
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion des utilisateurs - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/dashboard" class="navbar-brand">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard" class="nav-link">Tableau de bord</a>
            <a href="<%= ctx %>/admin/utilisateurs" class="nav-link active">Utilisateurs</a>
            <a href="<%= ctx %>/admin/assurances" class="nav-link">Assurances</a>
            <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
        </div>
    </nav>

    <div class="container wide">

        <!-- LISTE DES UTILISATEURS -->
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Administration des utilisateurs</h1>
                    <p class="page-subtitle">Gérez les comptes clients, agents et administrateurs</p>
                </div>
                <a href="<%= ctx %>/admin/assurances" class="btn-action btn-action-secondary">Gérer les assurances</a>
            </div>

            <% if (utilisateurs != null && !utilisateurs.isEmpty()) { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Nom</th>
                                <th>Prénom</th>
                                <th>Email</th>
                                <th>Rôle</th>
                                <th>Statut</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Utilisateur user : utilisateurs) { %>
                                <tr>
                                    <td><%= user.getId() %></td>
                                    <td><strong><%= afficher(user.getNom()) %></strong></td>
                                    <td><%= afficher(user.getPrenom()) %></td>
                                    <td><%= afficher(user.getEmail()) %></td>
                                    <td><span class="role-badge"><%= user.getRole() %></span></td>

                                    <!-- Statut actif ou desactive -->
                                    <td>
                                        <% if (user.isActif()) { %>
                                            <span class="badge badge-ACTIF">ACTIF</span>
                                        <% } else { %>
                                            <span class="badge badge-SUSPENDU">DÉSACTIVÉ</span>
                                        <% } %>
                                    </td>

                                    <td>
                                        <div class="action-links">
                                            <a href="<%= ctx %>/admin/utilisateurs?action=modifier&id=<%= user.getId() %>"
                                               class="btn-action-secondary btn-small">Modifier</a>

                                            <% if (user.getRole() != Role.ADMIN) { %>

                                                <!-- Activer ou desactiver sans supprimer le compte -->
                                                <form action="<%= ctx %>/admin/utilisateurs" method="post"
                                                      style="display:inline;"
                                                      onsubmit="return confirm('Confirmer ce changement de statut ?');">
                                                    <input type="hidden" name="id" value="<%= user.getId() %>">

                                                    <% if (user.isActif()) { %>
                                                        <input type="hidden" name="action" value="desactiverUtilisateur">
                                                        <button type="submit" class="btn-action-secondary btn-small">Désactiver</button>
                                                    <% } else { %>
                                                        <input type="hidden" name="action" value="activerUtilisateur">
                                                        <button type="submit" class="btn-action btn-small">Réactiver</button>
                                                    <% } %>
                                                </form>

                                                <!-- Suppression existante conservee -->
                                                <form action="<%= ctx %>/admin/utilisateurs" method="post"
                                                      style="display:inline;"
                                                      onsubmit="return confirm('Voulez-vous vraiment supprimer cet utilisateur ?');">
                                                    <input type="hidden" name="action" value="supprimerUtilisateur">
                                                    <input type="hidden" name="id" value="<%= user.getId() %>">
                                                    <button type="submit" class="btn-resilier">Supprimer</button>
                                                </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div class="empty-state">Aucun utilisateur trouvé.</div>
            <% } %>
        </div>

        <!-- MODIFICATION D'UN UTILISATEUR -->
        <% if (utilisateurAModifier != null) { %>
            <div class="card">
                <h2>Modifier un utilisateur</h2>

                <form action="<%= ctx %>/admin/utilisateurs" method="post">
                    <input type="hidden" name="action" value="modifierUtilisateur">
                    <input type="hidden" name="id" value="<%= utilisateurAModifier.getId() %>">

                    <div class="form-grid">
                        <div class="form-group">
                            <label>Nom</label>
                            <input type="text" name="nom" class="form-control"
                                   value="<%= afficher(utilisateurAModifier.getNom()) %>" required>
                        </div>
                        <div class="form-group">
                            <label>Prénom</label>
                            <input type="text" name="prenom" class="form-control"
                                   value="<%= afficher(utilisateurAModifier.getPrenom()) %>" required>
                        </div>
                        <div class="form-group">
                            <label>Email</label>
                            <input type="email" name="email" class="form-control"
                                   value="<%= afficher(utilisateurAModifier.getEmail()) %>" required>
                        </div>
                    </div>

                    <div class="action-links">
                        <button type="submit" class="btn-action">Enregistrer les modifications</button>
                        <a href="<%= ctx %>/admin/utilisateurs" class="btn-action-secondary">Annuler</a>
                    </div>
                </form>
            </div>
        <% } %>

        <!-- AJOUTER UN CLIENT -->
        <div class="card">
            <h2>Ajouter un client</h2>

            <form action="<%= ctx %>/admin/utilisateurs" method="post">
                <input type="hidden" name="action" value="ajouterClient">

                <div class="form-grid">
                    <div class="form-group">
                        <label>Nom</label>
                        <input type="text" name="nom" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Prénom</label>
                        <input type="text" name="prenom" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Mot de passe</label>
                        <input type="password" name="motDePasse" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Téléphone</label>
                        <input type="text" name="telephone" class="form-control">
                    </div>
                    <div class="form-group">
                        <label>Adresse</label>
                        <input type="text" name="adresse" class="form-control">
                    </div>
                    <div class="form-group">
                        <label>Numéro de sécurité sociale</label>
                        <input type="text" name="numeroSecuriteSociale" class="form-control">
                    </div>
                </div>

                <button type="submit" class="btn-action">Ajouter le client</button>
            </form>
        </div>

        <!-- AJOUTER UN AGENT -->
        <div class="card">
            <h2>Ajouter un agent</h2>

            <form action="<%= ctx %>/admin/utilisateurs" method="post">
                <input type="hidden" name="action" value="ajouterAgent">

                <div class="form-grid">
                    <div class="form-group">
                        <label>Nom</label>
                        <input type="text" name="nom" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Prénom</label>
                        <input type="text" name="prenom" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Mot de passe</label>
                        <input type="password" name="motDePasse" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Matricule</label>
                        <input type="text" name="matricule" class="form-control" required>
                    </div>
                </div>

                <button type="submit" class="btn-action">Ajouter l'agent</button>
            </form>
        </div>
    </div>

</body>
</html>
