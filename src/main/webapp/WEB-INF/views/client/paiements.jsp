<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map, com.assurance.model.Contrat, com.assurance.model.Paiement, com.assurance.model.StatutPaiement" %>
<%
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contrats");
    Map<Long, List<Paiement>> paiementsParContrat = (Map<Long, List<Paiement>>) request.getAttribute("paiementsParContrat");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes paiements - Assurance</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 16px; background: #f8fafc; color: #1e293b; }
        h1 { font-size: 1.4em; }
        h2 { font-size: 1.1em; margin-top: 24px; }
        table { width: 100%; border-collapse: collapse; background: #fff; font-size: 0.9em; }
        th, td { padding: 8px; border-bottom: 1px solid #e2e8f0; text-align: left; }
        th { background: #eef1f5; }
        .statut-VALIDE { color: #15803d; font-weight: bold; }
        .statut-EN_ATTENTE { color: #b45309; font-weight: bold; }
        .statut-ECHOUE, .statut-REMBOURSE { color: #dc2626; font-weight: bold; }
    </style>
</head>
<body>
    <h1>Mes paiements</h1>
    <p><a href="<%= ctx %>/dashboard">&larr; Retour au tableau de bord</a></p>

    <% if (contrats == null || contrats.isEmpty()) { %>
        <p>Vous n'avez aucun contrat.</p>
    <% } else { for (Contrat c : contrats) { %>
        <h2>Contrat <%= c.getNumeroContrat() %> (<%= c.getTypeAssurance().getNom() %>)</h2>
        <table>
            <thead>
                <tr>
                    <th>Référence</th>
                    <th>Montant</th>
                    <th>Échéance</th>
                    <th>Payé le</th>
                    <th>Mode</th>
                    <th>Statut</th>
                    <th>Quittance</th>
                </tr>
            </thead>
            <tbody>
            <% List<Paiement> liste = paiementsParContrat.get(c.getId());
               if (liste == null || liste.isEmpty()) { %>
                <tr><td colspan="7">Aucun paiement pour ce contrat.</td></tr>
            <% } else { for (Paiement p : liste) { %>
                <tr>
                    <td><%= p.getIdentifiantTransaction() %></td>
                    <td><%= p.getMontant() %> €</td>
                    <td><%= p.getDateEcheance() %></td>
                    <td><%= p.getDatePaiement() == null ? "-" : p.getDatePaiement().toLocalDate() %></td>
                    <td><%= p.getModePaiement() %></td>
                    <td class="statut-<%= p.getStatut() %>"><%= p.getStatut() %></td>
                    <td>
                        <% if (p.getStatut() == StatutPaiement.VALIDE) { %>
                            <a href="<%= ctx %>/client/quittance?id=<%= p.getId() %>">Voir</a>
                        <% } else { %>
                            -
                        <% } %>
                    </td>
                </tr>
            <% } } %>
            </tbody>
        </table>
    <% } } %>
</body>
</html>
