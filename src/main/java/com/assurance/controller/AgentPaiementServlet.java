package com.assurance.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.dao.ContratDAO;
import com.assurance.dao.PaiementDAO;
import com.assurance.model.Contrat;
import com.assurance.model.ModePaiement;
import com.assurance.model.Paiement;
import com.assurance.model.StatutContrat;
import com.assurance.model.StatutPaiement;

/**
 * Paiements côté agent : liste de tous les paiements, tous statuts confondus,
 * enregistrement d'un paiement sur un contrat, et validation d'un paiement en attente.
 * Protégée par AuthFilter (/agent/*) : accessible aux agents et aux admins.
 */
@WebServlet("/agent/paiements")
public class AgentPaiementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final double MONTANT_MAX = 1_000_000.0;

    private final PaiementDAO paiementDAO = new PaiementDAO();
    private final ContratDAO contratDAO = new ContratDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Paiement> tous = new ArrayList<>();
        for (StatutPaiement statut : StatutPaiement.values()) {
            tous.addAll(paiementDAO.findByStatutAvecContrat(statut));
        }
        request.setAttribute("paiements", tous);

        // Contrats sur lesquels un paiement peut être enregistré (pas les contrats résiliés)
        List<Contrat> contrats = new ArrayList<>();
        for (Contrat c : contratDAO.findAllWithDetails()) {
            if (c.getStatut() != StatutContrat.RESILIE) {
                contrats.add(c);
            }
        }
        request.setAttribute("contrats", contrats);
        request.setAttribute("modes", ModePaiement.values());

        // Messages affichés après une action (lus puis effacés)
        HttpSession session = request.getSession(false);
        if (session != null) {
            request.setAttribute("flashMessage", session.getAttribute("flashMessage"));
            request.setAttribute("flashError", session.getAttribute("flashError"));
            session.removeAttribute("flashMessage");
            session.removeAttribute("flashError");
        }

        request.getRequestDispatcher("/WEB-INF/views/agent/paiements.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        String message = null;
        String erreur = null;

        if ("enregistrer".equals(action)) {
            try {
                message = enregistrer(request);
            } catch (IllegalArgumentException e) {
                erreur = e.getMessage();
            }
        }

        else if ("valider".equals(action) || "echouer".equals(action)) {
            try {
                Long id = Long.valueOf(request.getParameter("id"));
                Paiement paiement = paiementDAO.findByIdAvecContrat(id);

                if (paiement == null) {
                    erreur = "Paiement introuvable.";
                } else if (paiement.getStatut() != StatutPaiement.EN_ATTENTE) {
                    erreur = "Seul un paiement en attente peut être validé ou marqué en échec.";
                } else if ("valider".equals(action)) {
                    paiement.validerPaiement();
                    paiementDAO.update(paiement);
                    message = "Paiement " + paiement.getIdentifiantTransaction() + " validé.";
                } else {
                    paiement.setStatut(StatutPaiement.ECHOUE);
                    paiementDAO.update(paiement);
                    message = "Paiement " + paiement.getIdentifiantTransaction() + " marqué en échec.";
                }
            } catch (NumberFormatException e) {
                erreur = "Paiement invalide.";
            }
        }

        else {
            erreur = "Action inconnue.";
        }

        HttpSession session = request.getSession(true);
        if (erreur != null) {
            session.setAttribute("flashError", erreur);
        } else {
            session.setAttribute("flashMessage", message);
        }
        response.sendRedirect(request.getContextPath() + "/agent/paiements");
    }

    // Vérifie la saisie puis enregistre le paiement. Renvoie le message de succès ;
    // une saisie invalide lève IllegalArgumentException avec le message à afficher.
    private String enregistrer(HttpServletRequest request) {
        Long contratId;
        double montant;
        ModePaiement mode;
        LocalDate echeance;

        try {
            contratId = Long.valueOf(request.getParameter("contratId"));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Veuillez choisir un contrat.");
        }
        try {
            montant = Double.parseDouble(request.getParameter("montant").trim().replace(',', '.'));
        } catch (NumberFormatException | NullPointerException e) {
            throw new IllegalArgumentException("Le montant doit être un nombre.");
        }
        try {
            mode = ModePaiement.valueOf(request.getParameter("mode"));
        } catch (IllegalArgumentException | NullPointerException e) {
            throw new IllegalArgumentException("Mode de paiement invalide.");
        }
        try {
            echeance = LocalDate.parse(request.getParameter("dateEcheance"));
        } catch (DateTimeParseException | NullPointerException e) {
            throw new IllegalArgumentException("La date d'échéance est obligatoire.");
        }
        String statut = request.getParameter("statut");

        if (!Double.isFinite(montant) || montant <= 0) {
            throw new IllegalArgumentException("Le montant doit être positif.");
        }
        if (montant > MONTANT_MAX) {
            throw new IllegalArgumentException("Le montant ne peut pas dépasser 1 000 000 €.");
        }
        if (!"VALIDE".equals(statut) && !"EN_ATTENTE".equals(statut)) {
            throw new IllegalArgumentException("Statut de paiement invalide.");
        }

        Contrat contrat = contratDAO.findByIdWithDetails(contratId);
        if (contrat == null) {
            throw new IllegalArgumentException("Contrat introuvable.");
        }
        if (contrat.getStatut() == StatutContrat.RESILIE) {
            throw new IllegalArgumentException("Impossible d'enregistrer un paiement sur un contrat résilié.");
        }

        Paiement paiement = new Paiement("PAY-" + System.currentTimeMillis(),
                montant, echeance, mode, contrat);
        if ("VALIDE".equals(statut)) {
            // Paiement reçu : on renseigne la date de paiement
            paiement.validerPaiement();
        }
        paiementDAO.save(paiement);

        return "Paiement " + paiement.getIdentifiantTransaction()
                + " de " + String.format("%.2f", montant) + " € enregistré sur le contrat "
                + contrat.getNumeroContrat() + ("VALIDE".equals(statut) ? " (payé)." : " (en attente).");
    }
}
