<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, com.assurance.model.Paiement" %>
<%
    List<Paiement> paiements = (List<Paiement>) request.getAttribute("paiements");
    String flash = (String) request.getAttribute("flashMessage");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Remboursements - Assurance</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 16px; background: #f8fafc; color: #1e293b; }
        h1 { font-size: 1.4em; }
        .flash { padding: 10px; background: #e8f0fe; border-left: 4px solid #1a73e8; margin-bottom: 12px; }
        table { width: 100%; border-collapse: collapse; background: #fff; font-size: 0.9em; }
        th, td { padding: 8px; border-bottom: 1px solid #e2e8f0; text-align: left; }
        th { background: #eef1f5; }
        button { padding: 5px 10px; border: none; border-radius: 4px; cursor: pointer; color: #fff; background: #7b1fa2; }
    </style>
</head>
<body>
    <h1>Remboursements</h1>
    <p><a href="<%= ctx %>/dashboard">&larr; Retour au tableau de bord</a></p>

    <% if (flash != null) { %>
        <div class="flash"><%= flash %></div>
    <% } %>

    <p>Paiements validés pouvant être remboursés :</p>
    <table>
        <thead>
            <tr>
                <th>Référence</th>
                <th>Client</th>
                <th>Contrat</th>
                <th>Montant</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
        <% if (paiements == null || paiements.isEmpty()) { %>
            <tr><td colspan="5">Aucun paiement validé.</td></tr>
        <% } else { for (Paiement p : paiements) { %>
            <tr>
                <td><%= p.getIdentifiantTransaction() %></td>
                <td><%= p.getContrat().getClient().getPrenom() %> <%= p.getContrat().getClient().getNom() %></td>
                <td><%= p.getContrat().getNumeroContrat() %></td>
                <td><%= p.getMontant() %> €</td>
                <td>
                    <form method="post" action="<%= ctx %>/agent/remboursements">
                        <input type="hidden" name="id" value="<%= p.getId() %>">
                        <button type="submit">Rembourser</button>
                    </form>
                </td>
            </tr>
        <% } } %>
        </tbody>
    </table>
</body>
</html>
