
package com.assurance.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import com.assurance.dao.ContratDAO;
import com.assurance.dao.SinistreDAO;
import com.assurance.model.Contrat;
import com.assurance.model.Role;
import com.assurance.model.Sinistre;
import com.assurance.model.TypeSinistre;
import com.assurance.model.Utilisateur;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/client/sinistres")
public class ClientSinistreServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ContratDAO contratDAO = new ContratDAO();
    private final SinistreDAO sinistreDAO = new SinistreDAO();

    // Verifier que l'utilisateur connecte est bien un client
    private Utilisateur clientConnecte(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return null;
        }

        Object utilisateur = session.getAttribute("currentUser");

        if (!(utilisateur instanceof Utilisateur)) {
            return null;
        }

        Utilisateur client = (Utilisateur) utilisateur;

        if (client.getRole() != Role.CLIENT) {
            return null;
        }

        return client;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        Utilisateur client = clientConnecte(request);

        if (client == null) {
            response.sendError(403, "Acces reserve aux clients.");
            return;
        }

        // Recuperer uniquement les contrats actifs du client
        List<Contrat> contratsActifs =
            contratDAO.findContratsActifsByClientId(client.getId());

        // Recuperer uniquement les sinistres de ce client
        List<Sinistre> sinistres =
            sinistreDAO.findByClientIdAvecDetails(client.getId());

        // Transmettre les donnees a la page JSP
        request.setAttribute("contratsActifs", contratsActifs);
        request.setAttribute("sinistres", sinistres);
        request.setAttribute("typesSinistre", TypeSinistre.values());

        // Recuperer un eventuel message de confirmation
        HttpSession session = request.getSession(false);

        Object message = session.getAttribute("messageSinistre");

        if (message != null) {
            request.setAttribute("messageSinistre", message);
            session.removeAttribute("messageSinistre");
        }

        request.getRequestDispatcher(
            "/WEB-INF/views/client/sinistres.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        Utilisateur client = clientConnecte(request);

        if (client == null) {
            response.sendError(403, "Acces reserve aux clients.");
            return;
        }

        try {
            // Recuperer les valeurs du formulaire
            Long contratId =
                Long.valueOf(request.getParameter("contratId"));

            LocalDate date =
                LocalDate.parse(request.getParameter("dateSurvenance"));

            TypeSinistre type =
                TypeSinistre.valueOf(request.getParameter("typeSinistre"));

            String description =
                request.getParameter("description");

            Double montant =
                Double.valueOf(request.getParameter("montantEstime"));

            // Verifier les donnees saisies
            if (description == null
                    || description.isBlank()
                    || description.length() > 5000
                    || date.isAfter(LocalDate.now())
                    || !Double.isFinite(montant)
                    || montant < 0) {

                response.sendError(400, "Donnees du sinistre invalides.");
                return;
            }

            // Verifier que le contrat appartient au client
            // et qu'il est actuellement actif
            Contrat contratChoisi = null;

            List<Contrat> contratsActifs =
                contratDAO.findContratsActifsByClientId(client.getId());

            for (Contrat contrat : contratsActifs) {

                if (contrat.getId().equals(contratId)) {
                    contratChoisi = contrat;
                    break;
                }
            }

            if (contratChoisi == null) {
                response.sendError(403, "Ce contrat n'est pas eligible.");
                return;
            }

            // La date du sinistre doit etre couverte par le contrat
            if (date.isBefore(contratChoisi.getDateDebut())
                    || date.isAfter(contratChoisi.getDateFin())) {

                response.sendError(
                    400, "Date du sinistre hors periode du contrat."
                );
                return;
            }

            // Generer un numero unique de sinistre
            String numero = "SIN-"
                + UUID.randomUUID()
                    .toString()
                    .replace("-", "")
                    .substring(0, 16)
                    .toUpperCase();

            // Creer le sinistre
            Sinistre sinistre = new Sinistre(
                numero,
                date,
                type,
                description.trim(),
                montant,
                contratChoisi
            );

            // Enregistrer le sinistre dans MySQL
            sinistreDAO.save(sinistre);

            // Afficher une confirmation apres la redirection
            request.getSession().setAttribute(
                "messageSinistre",
                "Sinistre declare : " + numero
            );

            response.sendRedirect(
                request.getContextPath() + "/client/sinistres"
            );

        } catch (IllegalArgumentException | NullPointerException e) {

            response.sendError(
                400, "Formulaire invalide : verifiez les champs."
            );
        }
    }
}
