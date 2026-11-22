
package com.assurance.controller;

import java.io.IOException;
import java.util.List;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.Set;

import org.hibernate.Transaction;
import org.hibernate.Session;

import com.assurance.dao.TypeAssuranceDAO;
import com.assurance.dao.GarantieDAO;
import com.assurance.model.Garantie;
import com.assurance.model.TypeAssurance;
import com.assurance.util.HibernateUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/assurances")
public class AdminAssuranceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private TypeAssuranceDAO typeDAO;
    private GarantieDAO garantieDAO;

    @Override
    public void init() {
        typeDAO = new TypeAssuranceDAO();
        garantieDAO = new GarantieDAO();
    }

    // Verifier si l'utilisateur est administrateur
    private boolean estAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        return session != null
            && "ADMIN".equals(session.getAttribute("userRole"))
            && session.getAttribute("currentUser") != null;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!estAdmin(request)) {
            response.sendError(403, "Acces reserve aux administrateurs");
            return;
        }

        String action = request.getParameter("action");

        // Recuperer une assurance a modifier
        if ("modifier".equals(action)) {

            try {
                Long id = Long.parseLong(request.getParameter("id"));

                TypeAssurance assurance = typeDAO.findById(id);

                if (assurance == null) {
                    response.sendError(404, "Assurance introuvable");
                    return;
                }

                request.setAttribute("assuranceAModifier", assurance);

            } catch (NumberFormatException e) {
                response.sendError(400, "Identifiant invalide");
                return;
            }
        }

        // Recuperer une garantie a modifier
        else if ("modifierGarantie".equals(action)) {
            try {
                Long id = Long.parseLong(request.getParameter("id"));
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

        // Charger les associations avant de fermer la session Hibernate
        List<TypeAssurance> assurances = typeDAO.findAllWithGaranties();

        request.setAttribute("garanties", garantieDAO.findAll());
        request.setAttribute("assurances", assurances);

        request.getRequestDispatcher(
            "/WEB-INF/views/gestion-assurances.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!estAdmin(request)) {
            response.sendError(403, "Acces reserve aux administrateurs");
            return;
        }

        String action = request.getParameter("action");

        // AJOUTER UNE ASSURANCE
        if ("ajouterAssurance".equals(action)) {

            String nom = request.getParameter("nom");
            String description = request.getParameter("description");
            String prixTexte = request.getParameter("prixDeBase");

            if (nom == null || nom.isBlank() ||
                nom.trim().length() > 100 ||
                prixTexte == null || prixTexte.isBlank()) {

                response.sendError(400, "Champs invalides");
                return;
            }

            try {
                Double prix = Double.parseDouble(prixTexte);

                if (!Double.isFinite(prix) || prix < 0) {
                    response.sendError(400, "Prix invalide");
                    return;
                }

                if (typeDAO.findByNom(nom.trim()).isPresent()) {
                    response.sendError(400, "Nom deja utilise");
                    return;
                }

                TypeAssurance assurance = new TypeAssurance(
                    nom.trim(), description, prix
                );

                typeDAO.save(assurance);

            } catch (NumberFormatException e) {
                response.sendError(400, "Prix invalide");
                return;
            }
        }

        // MODIFIER UNE ASSURANCE
        else if ("modifierAssurance".equals(action)) {

            try {
                Long id = Long.parseLong(request.getParameter("id"));
                String nom = request.getParameter("nom");
                String description = request.getParameter("description");
                String prixTexte = request.getParameter("prixDeBase");

                if (nom == null || nom.isBlank() ||
                    nom.trim().length() > 100 ||
                    prixTexte == null || prixTexte.isBlank()) {

                    response.sendError(400, "Champs invalides");
                    return;
                }

                Double prix = Double.parseDouble(prixTexte);

                if (!Double.isFinite(prix) || prix < 0) {
                    response.sendError(400, "Prix invalide");
                    return;
                }

                TypeAssurance assurance = typeDAO.findById(id);

                if (assurance == null) {
                    response.sendError(404, "Assurance introuvable");
                    return;
                }

                TypeAssurance autre =
                    typeDAO.findByNom(nom.trim()).orElse(null);

                if (autre != null && !autre.getId().equals(id)) {
                    response.sendError(400, "Nom deja utilise");
                    return;
                }

                assurance.setNom(nom.trim());
                assurance.setDescription(description);
                assurance.setPrixDeBase(prix);

                typeDAO.update(assurance);

            } catch (NumberFormatException e) {
                response.sendError(400, "Identifiant ou prix invalide");
                return;
            }
        }

        // AJOUTER UNE GARANTIE
        else if ("ajouterGarantie".equals(action)) {

            String nom = request.getParameter("nom");
            String description = request.getParameter("description");
            String plafondTexte = request.getParameter("montantPlafond");

            if (nom == null || nom.isBlank() ||
                nom.trim().length() > 100) {

                response.sendError(400, "Nom de garantie invalide");
                return;
            }

            try {
                double plafond = Double.parseDouble(plafondTexte);

                if (!Double.isFinite(plafond) || plafond < 0) {
                    response.sendError(400, "Plafond invalide");
                    return;
                }

                if (garantieDAO.findByNom(nom.trim()).isPresent()) {
                    response.sendError(400, "Nom de garantie deja utilise");
                    return;
                }

                garantieDAO.save(
                    new Garantie(nom.trim(), description, plafond)
                );

            } catch (NumberFormatException | NullPointerException e) {
                response.sendError(400, "Plafond invalide");
                return;
            }
        }

        // MODIFIER UNE GARANTIE
        // Attention : son plafond est commun a toutes les formules
        else if ("modifierGarantie".equals(action)) {

            try {
                Long id = Long.parseLong(request.getParameter("id"));
                String nom = request.getParameter("nom");
                String description = request.getParameter("description");
                String plafondTexte = request.getParameter("montantPlafond");

                if (nom == null || nom.isBlank() ||
                    nom.trim().length() > 100) {

                    response.sendError(400, "Nom de garantie invalide");
                    return;
                }

                double plafond = Double.parseDouble(plafondTexte);

                if (!Double.isFinite(plafond) || plafond < 0) {
                    response.sendError(400, "Plafond invalide");
                    return;
                }

                Garantie garantie = garantieDAO.findById(id);

                if (garantie == null) {
                    response.sendError(404, "Garantie introuvable");
                    return;
                }

                Garantie autre =
                    garantieDAO.findByNom(nom.trim()).orElse(null);

                if (autre != null && !autre.getId().equals(id)) {
                    response.sendError(400, "Nom de garantie deja utilise");
                    return;
                }

                garantie.setNom(nom.trim());
                garantie.setDescription(description);
                garantie.setMontantPlafond(plafond);

                garantieDAO.update(garantie);

            } catch (NumberFormatException | NullPointerException e) {
                response.sendError(
                    400, "Identifiant ou plafond invalide"
                );
                return;
            }
        }

        // ENREGISTRER LES GARANTIES D'UNE ASSURANCE
        else if ("enregistrerGaranties".equals(action)) {

            try {
                Long id = Long.parseLong(request.getParameter("id"));
                String[] valeurs =
                    request.getParameterValues("garantieIds");

                Set<Long> ids = new LinkedHashSet<>();

                if (valeurs != null) {
                    for (String valeur : valeurs) {
                        ids.add(Long.parseLong(valeur));
                    }
                }

                // Une transaction unique pour les associations
                try (Session hibernateSession =
                        HibernateUtil.getSessionFactory().openSession()) {

                    Transaction transaction =
                        hibernateSession.beginTransaction();

                    try {
                        TypeAssurance assurance =
                            hibernateSession.get(TypeAssurance.class, id);

                        if (assurance == null) {
                            transaction.rollback();
                            response.sendError(
                                404, "Assurance introuvable"
                            );
                            return;
                        }

                        List<Garantie> selections = new ArrayList<>();

                        for (Long garantieId : ids) {
                            Garantie garantie =
                                hibernateSession.get(
                                    Garantie.class, garantieId
                                );

                            if (garantie == null) {
                                transaction.rollback();
                                response.sendError(
                                    400,
                                    "Garantie inconnue : " + garantieId
                                );
                                return;
                            }

                            selections.add(garantie);
                        }

                        // Remplacer les anciennes associations
                        assurance.getGaranties().clear();
                        assurance.getGaranties().addAll(selections);

                        transaction.commit();

                    } catch (RuntimeException e) {
                        if (transaction.isActive()) {
                            transaction.rollback();
                        }
                        throw e;
                    }
                }

            } catch (NumberFormatException | NullPointerException e) {
                response.sendError(400, "Identifiant invalide");
                return;
            }
        }

        // SUPPRIMER UNE ASSURANCE
        else if ("supprimerAssurance".equals(action)) {

            try {
                Long id = Long.parseLong(request.getParameter("id"));

                TypeAssurance assurance = typeDAO.findById(id);

                if (assurance == null) {
                    response.sendError(404, "Assurance introuvable");
                    return;
                }

                // Ne pas supprimer une assurance utilisee
                try (Session session =
                        HibernateUtil.getSessionFactory().openSession()) {

                    Long nombreContrats = session.createQuery(
                        "select count(c) from Contrat c "
                        + "where c.typeAssurance.id = :id",
                        Long.class
                    )
                    .setParameter("id", id)
                    .getSingleResult();

                    if (nombreContrats > 0) {
                        response.sendError(
                            400,
                            "Impossible de supprimer cette assurance : "
                            + "des contrats sont associes"
                        );
                        return;
                    }
                }

                typeDAO.delete(assurance);

            } catch (NumberFormatException e) {
                response.sendError(400, "Identifiant invalide");
                return;
            }
        }

        else {
            response.sendError(400, "Action inconnue");
            return;
        }

        response.sendRedirect(
            request.getContextPath() + "/admin/assurances"
        );
    }
}
