<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.assurance.model.Paiement" %>
<%
    Paiement p = (Paiement) request.getAttribute("paiement");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quittance - Assurance</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 16px; background: #f8fafc; color: #1e293b; }
        .quittance { background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; max-width: 600px; margin: 16px auto; padding: 24px; }
        h1 { font-size: 1.3em; margin-top: 0; }
        dl { display: grid; grid-template-columns: max-content 1fr; gap: 6px 16px; }
        dt { font-weight: bold; }
        dd { margin: 0; }
        .actions { margin-top: 16px; }
        @media print { .actions, .retour { display: none; } }
    </style>
</head>
<body>
    <p class="retour"><a href="<%= ctx %>/client/paiements">&larr; Retour à mes paiements</a></p>

    <div class="quittance">
        <h1>Quittance de paiement</h1>
        <dl>
            <dt>Référence</dt><dd><%= p.getIdentifiantTransaction() %></dd>
            <dt>Client</dt><dd><%= p.getContrat().getClient().getPrenom() %> <%= p.getContrat().getClient().getNom() %></dd>
            <dt>Contrat</dt><dd><%= p.getContrat().getNumeroContrat() %> (<%= p.getContrat().getTypeAssurance().getNom() %>)</dd>
            <dt>Montant payé</dt><dd><%= p.getMontant() %> €</dd>
            <dt>Date d'échéance</dt><dd><%= p.getDateEcheance() %></dd>
            <dt>Date de paiement</dt><dd><%= p.getDatePaiement() == null ? "-" : p.getDatePaiement().toLocalDate() %></dd>
            <dt>Mode de paiement</dt><dd><%= p.getModePaiement() %></dd>
        </dl>
        <div class="actions retour">
            <button onclick="window.print()">Imprimer</button>
        </div>
    </div>
</body>
</html>
