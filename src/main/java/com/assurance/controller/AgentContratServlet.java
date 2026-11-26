package com.assurance.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import com.assurance.dao.ClientDAO;
import com.assurance.dao.ContratDAO;
import com.assurance.dao.GarantieDAO;
import com.assurance.dao.TypeAssuranceDAO;
import com.assurance.model.Client;
import com.assurance.model.Contrat;
import com.assurance.model.Garantie;
import com.assurance.model.StatutContrat;
import com.assurance.model.TypeAssurance;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Gestion des contrats par l'agent (sections 2.1 et 2.2).
 *
 * GET  /agent/contrats                          -> liste + recherche (?q=...)
 * GET  /agent/contrats?action=nouveau[&clientId] -> formulaire de création
 * GET  /agent/contrats?action=modifier&id=...    -> formulaire de modification
 * POST action=creer | modifier                   -> enregistrement après validation
 * POST action=activer | suspendre | resilier | renouveler | ajouterGarantie | retirerGarantie
 *
 * Protégée par AuthFilter (/agent/*) : accessible aux agents et aux admins.
 */
@WebServlet("/agent/contrats")
public class AgentContratServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String VUE_LISTE = "/WEB-INF/views/agent/gestion-contrats.jsp";
    private static final String VUE_FORMULAIRE = "/WEB-INF/views/agent/contrat-form.jsp";
    private static final double PRIME_MAX = 1_000_000.0;

    private final ContratDAO contratDAO = new ContratDAO();
    private final GarantieDAO garantieDAO = new GarantieDAO();
    private final ClientDAO clientDAO = new ClientDAO();
    private final TypeAssuranceDAO typeAssuranceDAO = new TypeAssuranceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("nouveau".equals(action)) {
            FormContrat form = new FormContrat();
            form.clientId = parseLong(request.getParameter("clientId"));
            form.dateDebut = LocalDate.now().toString();
            form.dateFin = LocalDate.now().plusYears(1).toString();
            form.statut = StatutContrat.EN_ATTENTE.name();
            afficherFormulaire(form, null, null, request, response);
            return;
        }

        if ("modifier".equals(action)) {
            Contrat contrat = chargerContratModifiable(request.getParameter("id"), response);
            if (contrat == null) {
                return;
            }
            afficherFormulaire(FormContrat.depuis(contrat), contrat, null, request, response);
            return;
        }

        String q = request.getParameter("q");
        request.setAttribute("contrats", contratDAO.rechercher(q));
        request.setAttribute("toutesGaranties", garantieDAO.findAll());
        request.setAttribute("q", (q != null) ? q : "");
        request.getRequestDispatcher(VUE_LISTE).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("creer".equals(action)) {
            creerContrat(request, response);
            return;
        }
        if ("modifier".equals(action)) {
            modifierContrat(request, response);
            return;
        }

        changerCycleDeVie(action, request, response);
    }

    // ===================== Création =====================

    private void creerContrat(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        FormContrat form = FormContrat.depuis(request);
        List<String> erreurs = new ArrayList<>();

        Client client = null;
        if (form.clientId == null) {
            erreurs.add("Veuillez choisir un client.");
        } else {
            client = clientDAO.findById(form.clientId);
            if (client == null) {
                erreurs.add("Le client sélectionné est introuvable.");
            } else if (!client.isActif()) {
                erreurs.add("Le compte de ce client est désactivé : impossible de lui créer un contrat.");
            }
        }

        StatutContrat statut = null;
        try {
            statut = StatutContrat.valueOf(form.statut);
        } catch (IllegalArgumentException | NullPointerException e) {
            // traité ci-dessous
        }
        if (statut != StatutContrat.EN_ATTENTE && statut != StatutContrat.ACTIF) {
            erreurs.add("Un nouveau contrat doit être EN_ATTENTE ou ACTIF.");
        }

        DonneesValidees donnees = validerChampsCommuns(form, erreurs);

        if (statut == StatutContrat.ACTIF && donnees.dateFin != null
                && donnees.dateFin.isBefore(LocalDate.now())) {
            erreurs.add("Un contrat actif ne peut pas avoir une date de fin déjà passée.");
        }

        if (!erreurs.isEmpty()) {
            afficherFormulaire(form, null, erreurs, request, response);
            return;
        }

        Contrat contrat = new Contrat(Contrat.genererNumero(), donnees.dateDebut, donnees.dateFin,
                donnees.prime, client, donnees.type);
        contrat.setStatut(statut);
        contrat.setGaranties(donnees.garanties);

        try {
            contratDAO.save(contrat);
        } catch (RuntimeException e) {
            erreurs.add("Erreur lors de l'enregistrement du contrat : " + e.getMessage());
            afficherFormulaire(form, null, erreurs, request, response);
            return;
        }

        response.sendRedirect(request.getContextPath() + "/agent/contrats?msg=cree&q="
                + java.net.URLEncoder.encode(contrat.getNumeroContrat(), "UTF-8"));
    }

    // ===================== Modification =====================

    private void modifierContrat(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Contrat contrat = chargerContratModifiable(request.getParameter("id"), response);
        if (contrat == null) {
            return;
        }

        FormContrat form = FormContrat.depuis(request);
        // Le client et le statut ne se modifient pas ici (statut : boutons du cycle de vie)
        form.id = contrat.getId();
        form.clientId = contrat.getClient().getId();
        form.statut = contrat.getStatut().name();

        List<String> erreurs = new ArrayList<>();
        DonneesValidees donnees = validerChampsCommuns(form, erreurs);

        if (contrat.getStatut() == StatutContrat.ACTIF && donnees.dateFin != null
                && donnees.dateFin.isBefore(LocalDate.now())) {
            erreurs.add("Ce contrat est actif : sa date de fin ne peut pas être déjà passée.");
        }

        if (!erreurs.isEmpty()) {
            afficherFormulaire(form, contrat, erreurs, request, response);
            return;
        }

        contrat.setTypeAssurance(donnees.type);
        contrat.setDateDebut(donnees.dateDebut);
        contrat.setDateFin(donnees.dateFin);
        contrat.setPrime(donnees.prime);
        contrat.setGaranties(donnees.garanties);

        try {
            contratDAO.update(contrat);
        } catch (RuntimeException e) {
            erreurs.add("Erreur lors de la mise à jour du contrat : " + e.getMessage());
            afficherFormulaire(form, contrat, erreurs, request, response);
            return;
        }

        response.sendRedirect(request.getContextPath() + "/agent/contrats?msg=modifie&q="
                + java.net.URLEncoder.encode(contrat.getNumeroContrat(), "UTF-8"));
    }

    // ===================== Validation commune =====================

    /** Vérifie type, dates, prime et garanties. Les erreurs sont ajoutées à la liste. */
    private DonneesValidees validerChampsCommuns(FormContrat form, List<String> erreurs) {
        DonneesValidees d = new DonneesValidees();

        if (form.typeAssuranceId == null) {
            erreurs.add("Veuillez choisir un type d'assurance.");
        } else {
            d.type = typeAssuranceDAO.findByIdWithGaranties(form.typeAssuranceId);
            if (d.type == null) {
                erreurs.add("Le type d'assurance sélectionné est introuvable.");
            }
        }

        d.dateDebut = parseDate(form.dateDebut);
        d.dateFin = parseDate(form.dateFin);
        if (d.dateDebut == null) {
            erreurs.add("La date de début est obligatoire et doit être une date valide.");
        }
        if (d.dateFin == null) {
            erreurs.add("La date de fin est obligatoire et doit être une date valide.");
        }
        if (d.dateDebut != null && d.dateFin != null && !d.dateFin.isAfter(d.dateDebut)) {
            erreurs.add("La date de fin doit être postérieure à la date de début.");
        }

        d.prime = parseMontant(form.prime);
        if (d.prime == null) {
            erreurs.add("La prime est obligatoire et doit être un nombre.");
        } else if (d.prime <= 0) {
            erreurs.add("La prime doit être strictement positive.");
        } else if (d.prime > PRIME_MAX) {
            erreurs.add("La prime ne peut pas dépasser " + String.format("%,.0f €", PRIME_MAX) + ".");
        }

        if (form.garantieIds.isEmpty()) {
            erreurs.add("Le contrat doit contenir au moins une garantie.");
        } else if (d.type != null) {
            // Seules les garanties proposées par le type choisi sont acceptées
            for (Long gId : form.garantieIds) {
                Garantie trouvee = null;
                for (Garantie g : d.type.getGaranties()) {
                    if (g.getId().equals(gId)) {
                        trouvee = g;
                        break;
                    }
                }
                if (trouvee == null) {
                    erreurs.add("Une garantie sélectionnée n'est pas proposée par l'assurance « "
                            + d.type.getNom() + " ».");
                    break;
                }
                d.garanties.add(trouvee);
            }
        }
        return d;
    }

    // ===================== Cycle de vie et garanties =====================

    private void changerCycleDeVie(String action, HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        Long contratId = parseLong(request.getParameter("contratId"));
        if (contratId == null || action == null) {
            response.sendRedirect(request.getContextPath() + "/agent/contrats");
            return;
        }

        Contrat contrat = contratDAO.findByIdWithDetails(contratId);
        if (contrat == null) {
            response.sendRedirect(request.getContextPath() + "/agent/contrats");
            return;
        }

        switch (action) {
            case "activer":
                contrat.activer();
                break;
            case "suspendre":
                contrat.suspendre();
                break;
            case "resilier":
                contrat.resilier();
                break;
            case "renouveler":
                LocalDate base = (contrat.getDateFin() != null && contrat.getDateFin().isAfter(LocalDate.now()))
                        ? contrat.getDateFin()
                        : LocalDate.now();
                contrat.renouveler(base.plusYears(1));
                break;
            case "ajouterGarantie":
                Long gId = parseLong(request.getParameter("garantieId"));
                if (gId != null) {
                    Garantie g = garantieDAO.findById(gId);
                    if (g != null && contrat.getGaranties().stream().noneMatch(x -> x.getId().equals(g.getId()))) {
                        contrat.getGaranties().add(g);
                    }
                }
                break;
            case "retirerGarantie":
                Long gRemove = parseLong(request.getParameter("garantieId"));
                if (gRemove != null) {
                    contrat.getGaranties().removeIf(x -> x.getId().equals(gRemove));
                }
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/agent/contrats");
                return;
        }

        contratDAO.update(contrat);
        response.sendRedirect(request.getContextPath() + "/agent/contrats?msg=ok");
    }

    // ===================== Outils =====================

    /** Charge un contrat modifiable ; envoie l'erreur HTTP adaptée et renvoie null sinon. */
    private Contrat chargerContratModifiable(String idParam, HttpServletResponse response) throws IOException {
        Long id = parseLong(idParam);
        if (id == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Identifiant de contrat invalide.");
            return null;
        }
        Contrat contrat = contratDAO.findByIdWithDetails(id);
        if (contrat == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Contrat introuvable.");
            return null;
        }
        if (contrat.getStatut() == StatutContrat.RESILIE) {
            response.sendError(HttpServletResponse.SC_CONFLICT, "Un contrat résilié ne peut plus être modifié.");
            return null;
        }
        return contrat;
    }

    private void afficherFormulaire(FormContrat form, Contrat contrat, List<String> erreurs,
                                    HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("form", form);
        request.setAttribute("contrat", contrat);
        request.setAttribute("erreurs", erreurs);
        request.setAttribute("typesAssurance", typeAssuranceDAO.findAllWithGaranties());
        if (contrat == null) {
            request.setAttribute("clients", clientDAO.rechercher(null));
        }
        request.getRequestDispatcher(VUE_FORMULAIRE).forward(request, response);
    }

    private static Long parseLong(String valeur) {
        if (valeur == null || valeur.isBlank()) {
            return null;
        }
        try {
            return Long.parseLong(valeur.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static LocalDate parseDate(String valeur) {
        if (valeur == null || valeur.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(valeur.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private static Double parseMontant(String valeur) {
        if (valeur == null || valeur.isBlank()) {
            return null;
        }
        try {
            double v = Double.parseDouble(valeur.trim().replace(',', '.').replace(" ", ""));
            return (Double.isNaN(v) || Double.isInfinite(v)) ? null : v;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** Valeurs saisies dans le formulaire, renvoyées telles quelles à la vue en cas d'erreur. */
    public static class FormContrat {
        private Long id;
        private Long clientId;
        private Long typeAssuranceId;
        private String dateDebut;
        private String dateFin;
        private String prime;
        private String statut;
        private Set<Long> garantieIds = new LinkedHashSet<>();

        static FormContrat depuis(HttpServletRequest request) {
            FormContrat f = new FormContrat();
            f.id = parseLong(request.getParameter("id"));
            f.clientId = parseLong(request.getParameter("clientId"));
            f.typeAssuranceId = parseLong(request.getParameter("typeAssuranceId"));
            f.dateDebut = request.getParameter("dateDebut");
            f.dateFin = request.getParameter("dateFin");
            f.prime = request.getParameter("prime");
            f.statut = request.getParameter("statut");
            String[] ids = request.getParameterValues("garantieIds");
            if (ids != null) {
                for (String s : ids) {
                    Long gId = parseLong(s);
                    if (gId != null) {
                        f.garantieIds.add(gId);
                    }
                }
            }
            return f;
        }

        static FormContrat depuis(Contrat c) {
            FormContrat f = new FormContrat();
            f.id = c.getId();
            f.clientId = c.getClient().getId();
            f.typeAssuranceId = c.getTypeAssurance().getId();
            f.dateDebut = (c.getDateDebut() != null) ? c.getDateDebut().toString() : "";
            f.dateFin = (c.getDateFin() != null) ? c.getDateFin().toString() : "";
            f.prime = (c.getPrime() != null) ? String.valueOf(c.getPrime()) : "";
            f.statut = c.getStatut().name();
            for (Garantie g : c.getGaranties()) {
                f.garantieIds.add(g.getId());
            }
            return f;
        }

        public Long getId() { return id; }
        public Long getClientId() { return clientId; }
        public Long getTypeAssuranceId() { return typeAssuranceId; }
        public String getDateDebut() { return dateDebut; }
        public String getDateFin() { return dateFin; }
        public String getPrime() { return prime; }
        public String getStatut() { return statut; }
        public Set<Long> getGarantieIds() { return garantieIds; }
    }

    /** Données converties et vérifiées, prêtes à être appliquées au contrat. */
    private static class DonneesValidees {
        TypeAssurance type;
        LocalDate dateDebut;
        LocalDate dateFin;
        Double prime;
        List<Garantie> garanties = new ArrayList<>();
    }
}
