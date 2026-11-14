<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map, java.util.Locale" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.Sinistre, com.assurance.model.StatutSinistre, com.assurance.model.Client, com.assurance.model.Agent" %>
<%!
    // Échappement HTML : protège la page contre l'injection de code (XSS)
    private static String esc(Object value) {
        if (value == null) return "";
        String s = value.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (char ch : s.toCharArray()) {
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }

    private static String euros(Double montant) {
        return (montant == null) ? "-" : String.format("%.2f €", montant);
    }

    private static String libelle(Object e) {
        return (e == null) ? "-" : e.toString().replace('_', ' ');
    }
%>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Sinistre> sinistres = (List<Sinistre>) request.getAttribute("sinistres");
    @SuppressWarnings("unchecked")
    Map<StatutSinistre, Integer> compteurs = (Map<StatutSinistre, Integer>) request.getAttribute("compteurs");
    Integer total = (Integer) request.getAttribute("totalSinistres");
    StatutSinistre filtre = (StatutSinistre) request.getAttribute("filtre");
    Sinistre sel = (Sinistre) request.getAttribute("selection");
    String flash = (String) request.getAttribute("flashMessage");
    String flashError = (String) request.getAttribute("flashError");
    String errorMessage = (String) request.getAttribute("errorMessage");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    String filtreParam = (filtre != null) ? "&statut=" + filtre.name() : "";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion des sinistres - Portail Assurance</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }
        body {
            background-color: #f8fafc;
            color: #1e293b;
            min-height: 100vh;
        }
        .navbar {
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 16px 32px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .navbar-brand {
            font-size: 18px;
            font-weight: 700;
            color: #0f172a;
            text-decoration: none;
        }
        .nav-links {
            display: flex;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }
        .nav-link {
            color: #334155;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            padding: 8px 12px;
            border-radius: 6px;
            transition: background-color 0.2s, color 0.2s;
        }
        .nav-link:hover {
            background-color: #f1f5f9;
            color: #0f172a;
        }
        .nav-link.active {
            background-color: #e0e7ff;
            color: #3730a3;
        }
        .btn-logout {
            background-color: #fee2e2;
            color: #dc2626;
            border: 1px solid #fecaca;
            padding: 10px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
            display: inline-block;
            transition: all 0.2s ease-in-out;
        }
        .btn-logout:hover {
            background-color: #dc2626;
            color: #ffffff;
        }
        .container {
            max-width: 960px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .card {
            background: #ffffff;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            padding: 28px;
            box-shadow: 0 2px 6px rgba(0, 0, 0, 0.04);
            margin-bottom: 24px;
        }
        .header-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }
        .page-title {
            font-size: 22px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 4px;
        }
        .page-subtitle {
            font-size: 14px;
            color: #64748b;
        }
        .section-title {
            font-size: 16px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 14px;
        }
        .btn-action {
            display: inline-flex;
            align-items: center;
            background-color: #2563eb;
            color: #ffffff;
            padding: 10px 18px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            border: none;
            cursor: pointer;
            transition: background-color 0.2s;
        }
        .btn-action:hover {
            background-color: #1d4ed8;
        }
        .btn-action-secondary {
            background-color: #f1f5f9;
            color: #334155;
            border: 1px solid #cbd5e1;
        }
        .btn-action-secondary:hover {
            background-color: #e2e8f0;
            color: #0f172a;
        }
        .btn-small {
            padding: 6px 12px;
            font-size: 12px;
        }
        .btn-rejeter {
            background-color: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
            padding: 10px 18px;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-rejeter:hover {
            background-color: #dc2626;
            color: #ffffff;
        }
        .alert {
            padding: 14px 16px;
            border-radius: 8px;
            font-size: 14px;
            margin-bottom: 20px;
            font-weight: 500;
        }
        .alert-success {
            background-color: #dcfce7;
            color: #166534;
            border: 1px solid #bbf7d0;
        }
        .alert-error {
            background-color: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }
        .table-wrap {
            overflow-x: auto;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }
        th, td {
            padding: 12px 14px;
            border-bottom: 1px solid #e2e8f0;
            text-align: left;
            vertical-align: middle;
        }
        th {
            background-color: #f8fafc;
            color: #475569;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 700;
        }
        tr:hover td {
            background-color: #f8fafc;
        }
        tr.ligne-active td {
            background-color: #eef2ff;
        }
        .badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 700;
        }
        .badge-DECLARE    { background-color: #e0e7ff; color: #3730a3; }
        .badge-EN_ANALYSE { background-color: #fef3c7; color: #92400e; }
        .badge-ACCEPTE    { background-color: #dcfce7; color: #166534; }
        .badge-REFUSE     { background-color: #fee2e2; color: #991b1b; }
        .badge-INDEMNISE  { background-color: #f1f5f9; color: #334155; }
        .empty-state {
            text-align: center;
            padding: 36px 16px;
            color: #64748b;
            font-size: 15px;
            background-color: #f8fafc;
            border-radius: 8px;
            border: 1px dashed #cbd5e1;
        }
        .filtres {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 20px;
        }
        .filtre {
            padding: 6px 12px;
            border-radius: 999px;
            border: 1px solid #cbd5e1;
            background-color: #ffffff;
            color: #334155;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
            transition: background-color 0.2s;
        }
        .filtre:hover {
            background-color: #f1f5f9;
        }
        .filtre.active {
            background-color: #e0e7ff;
            border-color: #c7d2fe;
            color: #3730a3;
        }
        .details-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 16px;
            margin-bottom: 20px;
        }
        .details-box {
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 18px 20px;
        }
        .details-box dl {
            display: grid;
            grid-template-columns: max-content 1fr;
            gap: 8px 16px;
            font-size: 14px;
        }
        .details-box dt {
            color: #64748b;
            font-weight: 600;
        }
        .details-box dd {
            color: #1e293b;
        }
        .texte-bloc {
            white-space: pre-line;
            font-size: 14px;
            line-height: 1.5;
            color: #334155;
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 20px;
        }
        .muted {
            color: #94a3b8;
        }
        .decision-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 16px;
            margin-top: 8px;
        }
        .decision {
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 20px;
        }
        .decision-ok { border-top: 4px solid #16a34a; }
        .decision-ko { border-top: 4px solid #dc2626; }
        .form-group {
            margin-bottom: 16px;
        }
        .form-group label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #475569;
            margin-bottom: 6px;
        }
        .form-control {
            width: 100%;
            padding: 10px 14px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 14px;
            color: #1e293b;
            background-color: #ffffff;
            outline: none;
            font-family: inherit;
        }
        textarea.form-control {
            resize: vertical;
        }
        .form-control:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
        }
        .closed-note {
            font-size: 14px;
            color: #64748b;
        }
    </style>
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/dashboard" class="navbar-brand">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard" class="nav-link">Tableau de bord</a>
            <a href="<%= ctx %>/agent/sinistres" class="nav-link active">Sinistres</a>
            <a href="<%= ctx %>/agent/remboursements" class="nav-link">Remboursements</a>
            <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
        </div>
    </nav>

    <div class="container">

        <% if (flash != null) { %>
            <div class="alert alert-success"><%= esc(flash) %></div>
        <% } %>
        <% if (flashError != null) { %>
            <div class="alert alert-error"><%= esc(flashError) %></div>
        <% } %>
        <% if (errorMessage != null) { %>
            <div class="alert alert-error"><%= esc(errorMessage) %></div>
        <% } %>

        <% if (sel != null) {
               Client cl = sel.getContrat().getClient();
               Agent ag = sel.getAgentInstructeur();
               StatutSinistre st = sel.getStatut();
               boolean enCours = (st == StatutSinistre.DECLARE || st == StatutSinistre.EN_ANALYSE);
        %>
        <!-- ===== Fiche de traitement ===== -->
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Sinistre <%= esc(sel.getNumeroSinistre()) %></h1>
                    <p class="page-subtitle">
                        <span class="badge badge-<%= st.name() %>"><%= libelle(st) %></span>
                        &nbsp;Déclaré le <%= (sel.getDateDeclaration() != null) ? sel.getDateDeclaration().format(fmt) : "-" %>
                    </p>
                </div>
                <a href="<%= ctx %>/agent/sinistres<%= (filtre != null) ? "?statut=" + filtre.name() : "" %>"
                   class="btn-action btn-action-secondary">Fermer</a>
            </div>

            <div class="details-grid">
                <div class="details-box">
                    <h2 class="section-title">Déclaration</h2>
                    <dl>
                        <dt>Type</dt><dd><%= libelle(sel.getTypeSinistre()) %></dd>
                        <dt>Survenu le</dt><dd><%= (sel.getDateSurvenance() != null) ? sel.getDateSurvenance().format(fmt) : "-" %></dd>
                        <dt>Montant estimé</dt><dd><%= euros(sel.getMontantEstime()) %></dd>
                        <dt>Indemnisation</dt><dd><strong><%= euros(sel.getMontantIndemnisation()) %></strong></dd>
                        <dt>Pièces</dt><dd><%= (sel.getPiecesJustificatives() != null) ? esc(sel.getPiecesJustificatives()) : "<span class=\"muted\">Aucune</span>" %></dd>
                    </dl>
                </div>
                <div class="details-box">
                    <h2 class="section-title">Assuré &amp; contrat</h2>
                    <dl>
                        <dt>Client</dt><dd><%= esc(cl.getPrenom()) %> <%= esc(cl.getNom()) %></dd>
                        <dt>Email</dt><dd><%= esc(cl.getEmail()) %></dd>
                        <dt>Contrat</dt><dd><%= esc(sel.getContrat().getNumeroContrat()) %></dd>
                        <dt>Formule</dt><dd><%= esc(sel.getContrat().getTypeAssurance().getNom()) %></dd>
                        <dt>Statut contrat</dt><dd><%= libelle(sel.getContrat().getStatut()) %></dd>
                        <dt>Instructeur</dt><dd><%= (ag != null) ? esc(ag.getPrenom() + " " + ag.getNom()) : "<span class=\"muted\">Non attribué</span>" %></dd>
                    </dl>
                </div>
            </div>

            <h2 class="section-title">Description</h2>
            <p class="texte-bloc"><%= (sel.getDescription() != null) ? esc(sel.getDescription()) : "<span class=\"muted\">Aucune description.</span>" %></p>

            <% if (sel.getCommentaireAgent() != null) { %>
                <h2 class="section-title">Commentaire de l'agent</h2>
                <p class="texte-bloc"><%= esc(sel.getCommentaireAgent()) %></p>
            <% } %>

            <% if (enCours) { %>
                <% if (st == StatutSinistre.DECLARE) { %>
                    <form method="post" action="<%= ctx %>/agent/sinistres" style="margin-bottom: 20px;">
                        <input type="hidden" name="id" value="<%= sel.getId() %>">
                        <input type="hidden" name="action" value="analyser">
                        <button type="submit" class="btn-action btn-action-secondary">Prendre en charge (passer en analyse)</button>
                    </form>
                <% } %>

                <div class="decision-grid">
                    <form method="post" action="<%= ctx %>/agent/sinistres" class="decision decision-ok">
                        <h2 class="section-title">Valider le sinistre</h2>
                        <input type="hidden" name="id" value="<%= sel.getId() %>">
                        <input type="hidden" name="action" value="valider">
                        <div class="form-group">
                            <label for="montant">Montant d'indemnisation (€)</label>
                            <input id="montant" class="form-control" type="number" name="montantIndemnisation"
                                   step="0.01" min="0.01" required
                                   value="<%= (sel.getMontantEstime() != null) ? String.format(Locale.US, "%.2f", sel.getMontantEstime()) : "" %>">
                        </div>
                        <div class="form-group">
                            <label for="comOk">Commentaire (optionnel)</label>
                            <textarea id="comOk" class="form-control" name="commentaire" rows="2"></textarea>
                        </div>
                        <button type="submit" class="btn-action">Valider</button>
                    </form>

                    <form method="post" action="<%= ctx %>/agent/sinistres" class="decision decision-ko"
                          onsubmit="return confirm('Confirmer le rejet de ce sinistre ?');">
                        <h2 class="section-title">Rejeter le sinistre</h2>
                        <input type="hidden" name="id" value="<%= sel.getId() %>">
                        <input type="hidden" name="action" value="rejeter">
                        <div class="form-group">
                            <label for="comKo">Motif du rejet</label>
                            <textarea id="comKo" class="form-control" name="commentaire" rows="4" required></textarea>
                        </div>
                        <button type="submit" class="btn-rejeter">Rejeter</button>
                    </form>
                </div>
            <% } else if (st == StatutSinistre.ACCEPTE) { %>
                <form method="post" action="<%= ctx %>/agent/sinistres"
                      onsubmit="return confirm('Confirmer le versement de l\'indemnisation ?');">
                    <input type="hidden" name="id" value="<%= sel.getId() %>">
                    <input type="hidden" name="action" value="indemniser">
                    <button type="submit" class="btn-action">Marquer comme indemnisé</button>
                </form>
            <% } else { %>
                <p class="closed-note">Ce dossier est clôturé.</p>
            <% } %>
        </div>
        <% } %>

        <!-- ===== Liste des sinistres ===== -->
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Gestion des sinistres</h1>
                    <p class="page-subtitle">Consultez les déclarations des assurés, validez ou rejetez les dossiers</p>
                </div>
            </div>

            <div class="filtres">
                <a href="<%= ctx %>/agent/sinistres" class="filtre <%= (filtre == null) ? "active" : "" %>">
                    Tous (<%= (total != null) ? total : 0 %>)
                </a>
                <% for (StatutSinistre s : StatutSinistre.values()) { %>
                    <a href="<%= ctx %>/agent/sinistres?statut=<%= s.name() %>"
                       class="filtre <%= (s == filtre) ? "active" : "" %>">
                        <%= libelle(s) %> (<%= (compteurs != null) ? compteurs.get(s) : 0 %>)
                    </a>
                <% } %>
            </div>

            <% if (sinistres == null || sinistres.isEmpty()) { %>
                <div class="empty-state">
                    Aucun sinistre<%= (filtre != null) ? " avec ce statut" : "" %> pour le moment.
                </div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>N° Sinistre</th>
                                <th>Client</th>
                                <th>Contrat</th>
                                <th>Type</th>
                                <th>Déclaré le</th>
                                <th>Estimé</th>
                                <th>Statut</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Sinistre s : sinistres) {
                                Client c = s.getContrat().getClient();
                                boolean actif = (sel != null && sel.getId().equals(s.getId()));
                                boolean aTraiter = (s.getStatut() == StatutSinistre.DECLARE || s.getStatut() == StatutSinistre.EN_ANALYSE);
                            %>
                                <tr<%= actif ? " class=\"ligne-active\"" : "" %>>
                                    <td><strong><%= esc(s.getNumeroSinistre()) %></strong></td>
                                    <td><%= esc(c.getPrenom()) %> <%= esc(c.getNom()) %></td>
                                    <td><%= esc(s.getContrat().getNumeroContrat()) %></td>
                                    <td><%= libelle(s.getTypeSinistre()) %></td>
                                    <td><%= (s.getDateDeclaration() != null) ? s.getDateDeclaration().format(fmt) : "-" %></td>
                                    <td><%= euros(s.getMontantEstime()) %></td>
                                    <td><span class="badge badge-<%= s.getStatut().name() %>"><%= libelle(s.getStatut()) %></span></td>
                                    <td>
                                        <a href="<%= ctx %>/agent/sinistres?id=<%= s.getId() %><%= filtreParam %>"
                                           class="btn-action btn-small <%= aTraiter ? "" : "btn-action-secondary" %>">
                                            <%= aTraiter ? "Traiter" : "Voir" %>
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

</body>
</html>
