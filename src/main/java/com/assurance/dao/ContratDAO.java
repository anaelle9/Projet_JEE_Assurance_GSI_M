package com.assurance.dao;

import com.assurance.model.Contrat;
import com.assurance.model.StatutContrat;
import org.hibernate.Session;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public class ContratDAO extends AbstractHibernateDAO<Contrat, Long> {

    public ContratDAO() {
        super(Contrat.class);
    }

    // Contrats d'un client avec typeAssurance et garanties chargés
    public List<Contrat> findByClientId(Long clientId) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "select distinct c from Contrat c "
                  + "join fetch c.client cl "
                  + "join fetch c.typeAssurance t "
                  + "left join fetch c.garanties "
                  + "where cl.id = :clientId order by c.dateDebut desc",
                    Contrat.class)
                .setParameter("clientId", clientId)
                .getResultList();
        }
    }

    // Tous les contrats avec client, type et garanties (pour Agent/Admin)
    public List<Contrat> findAllWithDetails() {
        try (Session session = getSession()) {
            return session.createQuery(
                    "select distinct c from Contrat c "
                  + "join fetch c.client cl "
                  + "join fetch c.typeAssurance t "
                  + "left join fetch c.garanties "
                  + "order by c.id desc",
                    Contrat.class)
                .getResultList();
        }
    }

    // Recherche par numéro de contrat, nom/prénom ou email du client
    public List<Contrat> rechercher(String motCle) {
        if (motCle == null || motCle.trim().isEmpty()) {
            return findAllWithDetails();
        }
        String pattern = "%" + motCle.trim().toLowerCase() + "%";
        try (Session session = getSession()) {
            return session.createQuery(
                    "select distinct c from Contrat c "
                  + "join fetch c.client cl "
                  + "join fetch c.typeAssurance t "
                  + "left join fetch c.garanties "
                  + "where lower(c.numeroContrat) like :q "
                  + "or lower(cl.nom) like :q "
                  + "or lower(cl.prenom) like :q "
                  + "or lower(cl.email) like :q "
                  + "order by c.id desc",
                    Contrat.class)
                .setParameter("q", pattern)
                .getResultList();
        }
    }

    // Contrat avec client, type et garanties chargés
    public Contrat findByIdWithDetails(Long id) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "select distinct c from Contrat c "
                  + "join fetch c.client "
                  + "join fetch c.typeAssurance "
                  + "left join fetch c.garanties "
                  + "where c.id = :id",
                    Contrat.class)
                .setParameter("id", id)
                .uniqueResult();
        }
    }

    public List<Contrat> findContratsActifs() {
        LocalDate today = LocalDate.now();
        try (Session session = getSession()) {
            return session.createQuery(
                    "select c from Contrat c "
                  + "join fetch c.client "
                  + "join fetch c.typeAssurance "
                  + "where c.statut = :statut "
                  + "and c.dateDebut <= :today and c.dateFin >= :today",
                    Contrat.class)
                .setParameter("statut", StatutContrat.ACTIF)
                .setParameter("today", today)
                .getResultList();
        }
    }

    public List<Contrat> findContratsActifsByClientId(Long clientId) {
        LocalDate today = LocalDate.now();
        try (Session session = getSession()) {
            return session.createQuery(
                    "select c from Contrat c "
                  + "join fetch c.typeAssurance "
                  + "where c.client.id = :clientId and c.statut = :statut "
                  + "and c.dateDebut <= :today and c.dateFin >= :today",
                    Contrat.class)
                .setParameter("clientId", clientId)
                .setParameter("statut", StatutContrat.ACTIF)
                .setParameter("today", today)
                .getResultList();
        }
    }

    public List<Contrat> findByStatut(StatutContrat statut) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "from Contrat c where c.statut = :statut", Contrat.class)
                .setParameter("statut", statut)
                .getResultList();
        }
    }

    public List<Contrat> findByTypeAssuranceId(Long typeId) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "from Contrat c where c.typeAssurance.id = :typeId", Contrat.class)
                .setParameter("typeId", typeId)
                .getResultList();
        }
    }

    public List<Contrat> findContratsExpirantAvant(int jours) {
        LocalDate today = LocalDate.now();
        try (Session session = getSession()) {
            return session.createQuery(
                    "select c from Contrat c join fetch c.client "
                  + "where c.statut = :statut and c.dateFin between :today and :limite "
                  + "order by c.dateFin",
                    Contrat.class)
                .setParameter("statut", StatutContrat.ACTIF)
                .setParameter("today", today)
                .setParameter("limite", today.plusDays(jours))
                .getResultList();
        }
    }

    // Nombre de contrats par client : clé = id du client
    public Map<Long, Long> compterParClient() {
        Map<Long, Long> resultat = new HashMap<>();
        try (Session session = getSession()) {
            List<Object[]> rows = session.createQuery(
                    "select c.client.id, count(c) from Contrat c group by c.client.id",
                    Object[].class)
                .getResultList();
            for (Object[] row : rows) {
                resultat.put((Long) row[0], (Long) row[1]);
            }
        }
        return resultat;
    }

    public Optional<Contrat> findByNumero(String numeroContrat) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "from Contrat c where c.numeroContrat = :num", Contrat.class)
                .setParameter("num", numeroContrat)
                .uniqueResultOptional();
        }
    }
}