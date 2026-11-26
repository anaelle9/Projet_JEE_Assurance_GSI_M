package com.assurance.controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.dao.GarantieDAO;
import com.assurance.model.Garantie;

/**
 * Gestion des garanties par l'agent (sections 2.1 et 2.4) :
 * liste, création, modification et suppression.
 * L'association d'une garantie à un contrat se fait depuis /agent/contrats.
 * Protégée par AuthFilter (/agent/*) : accessible aux agents et aux admins.
 */
@WebServlet("/agent/garanties")
public class AgentGarantieServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final GarantieDAO garantieDAO = new GarantieDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Garantie à modifier (formulaire pré-rempli)
        if ("modifier".equals(request.getParameter("action"))) {
            try {
                Long id = Long.valueOf(request.getParameter("id"));
                Garantie garantie = garantieDAO.findById(id);
                if (garantie == null) {
                    response.sendError(404, "Garantie introuvable");
                    return;
                }
                request.setAttribute("garantieAModifier", garantie);
            } catch (NumberFormatException e) {
                response.sendError(400, "Identifiant invalide");
                return;
            }
        }

        request.setAttribute("garanties", garantieDAO.findAll());
        request.setAttribute("nbContrats", garantieDAO.compterContratsParGarantie());
        request.setAttribute("nbFormules", garantieDAO.compterTypesParGarantie());

        // Messages affichés après une action (lus puis effacés)
        HttpSession session = request.getSession(false);
        if (session != null) {
            request.setAttribute("flashMessage", session.getAttribute("flashMessage"));
            request.setAttribute("flashError", session.getAttribute("flashError"));
            session.removeAttribute("flashMessage");
            session.removeAttribute("flashError");
        }

        request.getRequestDispatcher("/WEB-INF/views/agent/garanties.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        String message = null;
        String erreur = null;

        try {
            if ("ajouter".equals(action)) {
                String nom = request.getParameter("nom");
                String description = request.getParameter("description");
                Double plafond = lirePlafond(request.getParameter("montantPlafond"));

                if (nom == null || nom.isBlank() || nom.trim().length() > 100) {
                    erreur = "Le nom est obligatoire (100 caractères maximum).";
                } else if (plafond == null) {
                    erreur = "Le plafond doit être un nombre positif.";
                } else if (garantieDAO.findByNom(nom.trim()).isPresent()) {
                    erreur = "Une garantie porte déjà ce nom.";
                } else {
                    garantieDAO.save(new Garantie(nom.trim(), nettoyer(description), plafond));
                    message = "Garantie « " + nom.trim() + " » créée.";
                }
            }

            else if ("modifier".equals(action)) {
                Long id = Long.valueOf(request.getParameter("id"));
                String nom = request.getParameter("nom");
                String description = request.getParameter("description");
                Double plafond = lirePlafond(request.getParameter("montantPlafond"));

                Garantie garantie = garantieDAO.findById(id);
                Garantie autre = (nom == null) ? null : garantieDAO.findByNom(nom.trim()).orElse(null);

                if (garantie == null) {
                    erreur = "Garantie introuvable.";
                } else if (nom == null || nom.isBlank() || nom.trim().length() > 100) {
                    erreur = "Le nom est obligatoire (100 caractères maximum).";
                } else if (plafond == null) {
                    erreur = "Le plafond doit être un nombre positif.";
                } else if (autre != null && !autre.getId().equals(id)) {
                    erreur = "Une garantie porte déjà ce nom.";
                } else {
                    // Le plafond est commun à tous les contrats qui ont cette garantie
                    garantie.setNom(nom.trim());
                    garantie.setDescription(nettoyer(description));
                    garantie.setMontantPlafond(plafond);
                    garantieDAO.update(garantie);
                    message = "Garantie « " + garantie.getNom() + " » modifiée.";
                }
            }

            else if ("supprimer".equals(action)) {
                Long id = Long.valueOf(request.getParameter("id"));
                Garantie garantie = garantieDAO.findById(id);

                if (garantie == null) {
                    erreur = "Garantie introuvable.";
                } else if (!garantieDAO.supprimerSiInutilisee(id)) {
                    // Ne pas supprimer une garantie présente dans un contrat
                    erreur = "Impossible de supprimer « " + garantie.getNom()
                           + " » : elle est utilisée par au moins un contrat.";
                } else {
                    message = "Garantie « " + garantie.getNom() + " » supprimée.";
                }
            }

            else {
                erreur = "Action inconnue.";
            }
        } catch (NumberFormatException | NullPointerException e) {
            erreur = "Identifiant de garantie invalide.";
        }

        HttpSession session = request.getSession(true);
        if (erreur != null) {
            session.setAttribute("flashError", erreur);
        } else {
            session.setAttribute("flashMessage", message);
        }
        response.sendRedirect(request.getContextPath() + "/agent/garanties");
    }

    // Plafond positif ou nul, sinon null
    private Double lirePlafond(String valeur) {
        try {
            double plafond = Double.parseDouble(valeur.trim().replace(',', '.'));
            return (Double.isFinite(plafond) && plafond >= 0) ? plafond : null;
        } catch (NumberFormatException | NullPointerException e) {
            return null;
        }
    }

    // Description vide -> null
    private String nettoyer(String valeur) {
        return (valeur == null || valeur.isBlank()) ? null : valeur.trim();
    }
}
