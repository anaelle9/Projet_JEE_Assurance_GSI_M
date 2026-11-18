<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.assurance.model.TypeAssurance" %>
<%!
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
    List<TypeAssurance> assurances = (List<TypeAssurance>) request.getAttribute("assurances");
    TypeAssurance assuranceAModifier = (TypeAssurance) request.getAttribute("assuranceAModifier");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion des assurances - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/dashboard" class="navbar-brand">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard" class="nav-link">Tableau de bord</a>
            <a href="<%= ctx %>/admin/utilisateurs" class="nav-link">Utilisateurs</a>
            <a href="<%= ctx %>/admin/assurances" class="nav-link active">Assurances</a>
            <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
        </div>
    </nav>

    <div class="container wide">
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Administration des formules d'assurance</h1>
                    <p class="page-subtitle">Configurez le catalogue des contrats et leurs tarifs de base</p>
                </div>
                <a href="<%= ctx %>/admin/utilisateurs" class="btn-action btn-action-secondary">Retour aux utilisateurs</a>
            </div>

            <% if (assurances != null && !assurances.isEmpty()) { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Nom</th>
                                <th>Description</th>
                                <th>Prix de base</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (TypeAssurance assurance : assurances) { %>
                                <tr>
                                    <td><%= assurance.getId() %></td>
                                    <td><strong><%= afficher(assurance.getNom()) %></strong></td>
                                    <td><%= afficher(assurance.getDescription()) %></td>
                                    <td><strong><%= String.format("%.2f €", assurance.getPrixDeBase()) %></strong></td>
                                    <td>
                                        <div class="action-links">
                                            <a href="<%= ctx %>/admin/assurances?action=modifier&id=<%= assurance.getId() %>"
                                               class="btn-action-secondary btn-small">Modifier</a>
                                            <form action="<%= ctx %>/admin/assurances" method="post" style="display:inline;"
                                                  onsubmit="return confirm('Voulez-vous supprimer cette assurance ?');">
                                                <input type="hidden" name="action" value="supprimerAssurance">
                                                <input type="hidden" name="id" value="<%= assurance.getId() %>">
                                                <button type="submit" class="btn-resilier">Supprimer</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div class="empty-state">Aucune assurance disponible.</div>
            <% } %>
        </div>

        <% if (assuranceAModifier != null) { %>
            <div class="card">
                <h2>Modifier une assurance</h2>
                <form action="<%= ctx %>/admin/assurances" method="post">
                    <input type="hidden" name="action" value="modifierAssurance">
                    <input type="hidden" name="id" value="<%= assuranceAModifier.getId() %>">
                    <div class="form-grid">
                        <div class="form-group">
                            <label>Nom</label>
                            <input type="text" name="nom" class="form-control" maxlength="100"
                                   value="<%= afficher(assuranceAModifier.getNom()) %>" required>
                        </div>
                        <div class="form-group">
                            <label>Description</label>
                            <input type="text" name="description" class="form-control"
                                   value="<%= afficher(assuranceAModifier.getDescription()) %>">
                        </div>
                        <div class="form-group">
                            <label>Prix de base (€)</label>
                            <input type="number" name="prixDeBase" class="form-control" min="0" step="0.01"
                                   value="<%= assuranceAModifier.getPrixDeBase() %>" required>
                        </div>
                    </div>
                    <div class="action-links">
                        <button type="submit" class="btn-action">Enregistrer les modifications</button>
                        <a href="<%= ctx %>/admin/assurances" class="btn-action-secondary">Annuler</a>
                    </div>
                </form>
            </div>
        <% } %>

        <div class="card">
            <h2>Ajouter une assurance</h2>
            <form action="<%= ctx %>/admin/assurances" method="post">
                <input type="hidden" name="action" value="ajouterAssurance">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Nom</label>
                        <input type="text" name="nom" class="form-control" maxlength="100" required>
                    </div>
                    <div class="form-group">
                        <label>Description</label>
                        <input type="text" name="description" class="form-control">
                    </div>
                    <div class="form-group">
                        <label>Prix de base (€)</label>
                        <input type="number" name="prixDeBase" class="form-control" min="0" step="0.01" required>
                    </div>
                </div>
                <button type="submit" class="btn-action">Ajouter l'assurance</button>
            </form>
        </div>
    </div>

</body>
</html>