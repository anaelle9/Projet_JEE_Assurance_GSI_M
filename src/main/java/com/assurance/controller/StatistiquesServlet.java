package com.assurance.controller;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.hibernate.Session;

import com.assurance.model.Role;
import com.assurance.model.StatutContrat;
import com.assurance.model.StatutPaiement;
import com.assurance.model.StatutSinistre;
import com.assurance.model.TypeSinistre;
import com.assurance.model.Utilisateur;
import com.assurance.util.HibernateUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/agent/statistiques")
public class StatistiquesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Utilisateur u = (session != null) ? (Utilisateur) session.getAttribute("currentUser") : null;
        if (u == null || (u.getRole() != Role.AGENT && u.getRole() != Role.ADMIN)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try (Session hb = HibernateUtil.getSessionFactory().openSession()) {

            // 1. Compteurs globaux utilisateurs
            long totalClients = hb.createQuery("select count(c) from Client c", Long.class).getSingleResult();
            long totalAgents = hb.createQuery("select count(a) from Agent a", Long.class).getSingleResult();

            // 2. Contrats : total et répartition par statut
            long totalContrats = hb.createQuery("select count(c) from Contrat c", Long.class).getSingleResult();
            Map<String, Long> contratsParStatut = new LinkedHashMap<>();
            for (StatutContrat st : StatutContrat.values()) {
                Long nb = hb.createQuery("select count(c) from Contrat c where c.statut = :st", Long.class)
                        .setParameter("st", st)
                        .getSingleResult();
                contratsParStatut.put(st.name(), nb);
            }

            // 3. Répartition des contrats par type d'assurance (formule)
            List<Object[]> rowsType = hb.createQuery(
                    "select t.nom, count(c), coalesce(sum(c.prime), 0) "
                  + "from Contrat c join c.typeAssurance t "
                  + "group by t.id, t.nom order by count(c) desc", Object[].class)
                    .getResultList();
            Map<String, Long> contratsParType = new LinkedHashMap<>();
            Map<String, Double> primesParType = new LinkedHashMap<>();
            for (Object[] row : rowsType) {
                String nomType = (String) row[0];
                contratsParType.put(nomType, (Long) row[1]);
                primesParType.put(nomType, ((Number) row[2]).doubleValue());
            }

            // 4. Sinistres : total et répartition par statut
            long totalSinistres = hb.createQuery("select count(s) from Sinistre s", Long.class).getSingleResult();
            Map<String, Long> sinistresParStatut = new LinkedHashMap<>();
            for (StatutSinistre st : StatutSinistre.values()) {
                Long nb = hb.createQuery("select count(s) from Sinistre s where s.statut = :st", Long.class)
                        .setParameter("st", st)
                        .getSingleResult();
                sinistresParStatut.put(st.name(), nb);
            }

            Map<String, Long> sinistresParType = new LinkedHashMap<>();
            for (TypeSinistre ts : TypeSinistre.values()) {
                Long nb = hb.createQuery("select count(s) from Sinistre s where s.typeSinistre = :ts", Long.class)
                        .setParameter("ts", ts)
                        .getSingleResult();
                sinistresParType.put(ts.name(), nb);
            }

            // 5. Indicateurs financiers (Chiffre d'affaires, primes actives, indemnisations)
            Double chiffreAffaires = hb.createQuery(
                    "select coalesce(sum(p.montant), 0) from Paiement p where p.statut = :st", Double.class)
                    .setParameter("st", StatutPaiement.VALIDE)
                    .getSingleResult();

            Double paiementsEnAttente = hb.createQuery(
                    "select coalesce(sum(p.montant), 0) from Paiement p where p.statut = :st", Double.class)
                    .setParameter("st", StatutPaiement.EN_ATTENTE)
                    .getSingleResult();

            Double primesAnnuellesActives = hb.createQuery(
                    "select coalesce(sum(c.prime), 0) from Contrat c where c.statut = :st", Double.class)
                    .setParameter("st", StatutContrat.ACTIF)
                    .getSingleResult();

            Double totalIndemnisations = hb.createQuery(
                    "select coalesce(sum(s.montantIndemnisation), 0) from Sinistre s "
                  + "where s.montantIndemnisation is not null", Double.class)
                    .getSingleResult();

            // Ratio sinistres / primes (taux de sinistralité)
            double tauxSinistralite = (primesAnnuellesActives != null && primesAnnuellesActives > 0)
                    ? (totalIndemnisations / primesAnnuellesActives) * 100.0
                    : 0.0;

            request.setAttribute("totalClients", totalClients);
            request.setAttribute("totalAgents", totalAgents);
            request.setAttribute("totalContrats", totalContrats);
            request.setAttribute("contratsParStatut", contratsParStatut);
            request.setAttribute("contratsParType", contratsParType);
            request.setAttribute("primesParType", primesParType);
            request.setAttribute("totalSinistres", totalSinistres);
            request.setAttribute("sinistresParStatut", sinistresParStatut);
            request.setAttribute("sinistresParType", sinistresParType);
            request.setAttribute("chiffreAffaires", chiffreAffaires);
            request.setAttribute("paiementsEnAttente", paiementsEnAttente);
            request.setAttribute("primesAnnuellesActives", primesAnnuellesActives);
            request.setAttribute("totalIndemnisations", totalIndemnisations);
            request.setAttribute("tauxSinistralite", tauxSinistralite);
        }

        request.getRequestDispatcher("/WEB-INF/views/agent/statistiques.jsp").forward(request, response);
    }
}