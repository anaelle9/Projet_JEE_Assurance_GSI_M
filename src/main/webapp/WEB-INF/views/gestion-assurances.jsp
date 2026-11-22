
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.assurance.model.TypeAssurance" %>
<%@ page import="com.assurance.model.Garantie" %>

<%!
    // Proteger l'affichage des donnees dans le HTML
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
    List<TypeAssurance> assurances =
        (List<TypeAssurance>) request.getAttribute("assurances");

    TypeAssurance assuranceAModifier =
        (TypeAssurance) request.getAttribute("assuranceAModifier");

    @SuppressWarnings("unchecked")
    List<Garantie> garanties =
        (List<Garantie>) request.getAttribute("garanties");

    Garantie garantieAModifier =
        (Garantie) request.getAttribute("garantieAModifier");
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

    <!-- NAVIGATION EXISTANTE -->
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

        <!-- LISTE DES ASSURANCES -->
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Administration des formules d'assurance</h1>
                    <p class="page-subtitle">Configurez les formules, les garanties et leurs plafonds</p>
                </div>
                <a href="<%= ctx %>/admin/utilisateurs"
                   class="btn-action btn-action-secondary">Retour aux utilisateurs</a>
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
                                <th>Garanties / Plafonds</th>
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

                                    <!-- GARANTIES DE CETTE ASSURANCE -->
                                    <td>
                                        <% if (assurance.getGaranties().isEmpty()) { %>
                                            Aucune garantie
                                        <% } else { %>
                                            <% for (Garantie g : assurance.getGaranties()) { %>
                                                <div>
                                                    <%= afficher(g.getNom()) %> :
                                                    <%= String.format("%.2f €", g.getMontantPlafond()) %>
                                                </div>
                                            <% } %>
                                        <% } %>
                                    </td>

                                    <td>
                                        <div class="action-links">
                                            <a href="<%= ctx %>/admin/assurances?action=modifier&id=<%= assurance.getId() %>"
                                               class="btn-action-secondary btn-small">Modifier</a>

                                            <a href="#garanties-assurance-<%= assurance.getId() %>"
                                               class="btn-action-secondary btn-small">Garanties</a>

                                            <form action="<%= ctx %>/admin/assurances"
                                                  method="post" style="display:inline;"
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

        <!-- ASSOCIATIONS DES GARANTIES AUX ASSURANCES -->
        <% if (assurances != null && !assurances.isEmpty()) { %>
            <div class="card">
                <h2>Garanties par formule</h2>
                <p class="page-subtitle">
                    Cochez les garanties puis enregistrez chaque formule.
                    Décocher une garantie ne la supprime pas de la base.
                </p>

                <% for (TypeAssurance assurance : assurances) { %>
                    <div id="garanties-assurance-<%= assurance.getId() %>"
                         style="margin:18px 0;">

                        <h3><%= afficher(assurance.getNom()) %></h3>

                        <form action="<%= ctx %>/admin/assurances" method="post">
                            <input type="hidden" name="action" value="enregistrerGaranties">
                            <input type="hidden" name="id" value="<%= assurance.getId() %>">

                            <% if (garanties != null && !garanties.isEmpty()) { %>
                                <% for (Garantie garantie : garanties) { %>
                                    <%
                                        boolean cochee = false;

                                        for (Garantie associee : assurance.getGaranties()) {
                                            if (associee.getId().equals(garantie.getId())) {
                                                cochee = true;
                                                break;
                                            }
                                        }
                                    %>

                                    <label style="display:inline-block; margin:6px 16px 6px 0;">
                                        <input type="checkbox"
                                               name="garantieIds"
                                               value="<%= garantie.getId() %>"
                                               <%= cochee ? "checked" : "" %>>

                                        <%= afficher(garantie.getNom()) %>
                                        (<%= String.format("%.2f €", garantie.getMontantPlafond()) %>)
                                    </label>
                                <% } %>
                            <% } else { %>
                                <p>Aucune garantie créée pour le moment.</p>
                            <% } %>

                            <div>
                                <button type="submit" class="btn-action">
                                    Enregistrer les garanties de cette formule
                                </button>
                            </div>
                        </form>
                    </div>
                <% } %>
            </div>
        <% } %>

        <!-- CATALOGUE DES GARANTIES -->
        <div class="card">
            <h2>Catalogue des garanties et plafonds</h2>

            <p class="page-subtitle">
                Attention : modifier un plafond change la garantie pour toutes
                les formules qui l'utilisent, y compris les références existantes.
            </p>

            <% if (garanties != null && !garanties.isEmpty()) { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Nom</th>
                                <th>Description</th>
                                <th>Plafond</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Garantie garantie : garanties) { %>
                                <tr>
                                    <td><%= afficher(garantie.getNom()) %></td>
                                    <td><%= afficher(garantie.getDescription()) %></td>
                                    <td><%= String.format("%.2f €", garantie.getMontantPlafond()) %></td>
                                    <td>
                                        <a href="<%= ctx %>/admin/assurances?action=modifierGarantie&id=<%= garantie.getId() %>"
                                           class="btn-action-secondary btn-small">Modifier</a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <p>Aucune garantie créée.</p>
            <% } %>
        </div>

        <!-- MODIFIER UNE GARANTIE -->
        <% if (garantieAModifier != null) { %>
            <div class="card">
                <h2>Modifier une garantie</h2>

                <form action="<%= ctx %>/admin/assurances" method="post">
                    <input type="hidden" name="action" value="modifierGarantie">
                    <input type="hidden" name="id" value="<%= garantieAModifier.getId() %>">

                    <div class="form-grid">
                        <div class="form-group">
                            <label>Nom</label>
                            <input type="text" name="nom" maxlength="100"
                                   class="form-control"
                                   value="<%= afficher(garantieAModifier.getNom()) %>" required>
                        </div>

                        <div class="form-group">
                            <label>Description</label>
                            <input type="text" name="description"
                                   class="form-control"
                                   value="<%= afficher(garantieAModifier.getDescription()) %>">
                        </div>

                        <div class="form-group">
                            <label>Plafond (€)</label>
                            <input type="number" name="montantPlafond"
                                   min="0" step="0.01" class="form-control"
                                   value="<%= garantieAModifier.getMontantPlafond() %>" required>
                        </div>
                    </div>

                    <button type="submit" class="btn-action">Enregistrer la garantie</button>
                    <a href="<%= ctx %>/admin/assurances"
                       class="btn-action-secondary">Annuler</a>
                </form>
            </div>
        <% } %>

        <!-- AJOUTER UNE GARANTIE -->
        <div class="card">
            <h2>Ajouter une garantie</h2>

            <form action="<%= ctx %>/admin/assurances" method="post">
                <input type="hidden" name="action" value="ajouterGarantie">

                <div class="form-grid">
                    <div class="form-group">
                        <label>Nom</label>
                        <input type="text" name="nom" maxlength="100"
                               class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Description</label>
                        <input type="text" name="description" class="form-control">
                    </div>

                    <div class="form-group">
                        <label>Plafond (€)</label>
                        <input type="number" name="montantPlafond"
                               min="0" step="0.01" class="form-control" required>
                    </div>
                </div>

                <button type="submit" class="btn-action">Ajouter la garantie</button>
            </form>
        </div>

        <!-- MODIFIER UNE ASSURANCE -->
        <% if (assuranceAModifier != null) { %>
            <div class="card">
                <h2>Modifier une assurance</h2>

                <form action="<%= ctx %>/admin/assurances" method="post">
                    <input type="hidden" name="action" value="modifierAssurance">
                    <input type="hidden" name="id" value="<%= assuranceAModifier.getId() %>">

                    <div class="form-grid">
                        <div class="form-group">
                            <label>Nom</label>
                            <input type="text" name="nom" class="form-control"
                                   maxlength="100"
                                   value="<%= afficher(assuranceAModifier.getNom()) %>" required>
                        </div>

                        <div class="form-group">
                            <label>Description</label>
                            <input type="text" name="description" class="form-control"
                                   value="<%= afficher(assuranceAModifier.getDescription()) %>">
                        </div>

                        <div class="form-group">
                            <label>Prix de base (€)</label>
                            <input type="number" name="prixDeBase" class="form-control"
                                   min="0" step="0.01"
                                   value="<%= assuranceAModifier.getPrixDeBase() %>" required>
                        </div>
                    </div>

                    <div class="action-links">
                        <button type="submit" class="btn-action">
                            Enregistrer les modifications
                        </button>
                        <a href="<%= ctx %>/admin/assurances"
                           class="btn-action-secondary">Annuler</a>
                    </div>
                </form>
            </div>
        <% } %>

        <!-- AJOUTER UNE ASSURANCE -->
        <div class="card">
            <h2>Ajouter une assurance</h2>

            <form action="<%= ctx %>/admin/assurances" method="post">
                <input type="hidden" name="action" value="ajouterAssurance">

                <div class="form-grid">
                    <div class="form-group">
                        <label>Nom</label>
                        <input type="text" name="nom" class="form-control"
                               maxlength="100" required>
                    </div>

                    <div class="form-group">
                        <label>Description</label>
                        <input type="text" name="description" class="form-control">
                    </div>

                    <div class="form-group">
                        <label>Prix de base (€)</label>
                        <input type="number" name="prixDeBase" class="form-control"
                               min="0" step="0.01" required>
                    </div>
                </div>

                <button type="submit" class="btn-action">Ajouter l'assurance</button>
            </form>
        </div>

    </div>

</body>
</html>
