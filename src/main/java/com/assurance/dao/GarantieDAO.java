package com.assurance.dao;

import com.assurance.model.Garantie;
import com.assurance.model.TypeAssurance;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public class GarantieDAO extends AbstractHibernateDAO<Garantie, Long> {

    public GarantieDAO() {
        super(Garantie.class);
    }

    // Garanties proposées par un type d'assurance
    public List<Garantie> findGarantiesByType(Long typeAssuranceId) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "select g from TypeAssurance t join t.garanties g "
                  + "where t.id = :typeId order by g.nom",
                    Garantie.class)
                .setParameter("typeId", typeAssuranceId)
                .getResultList();
        }
    }

    // Garanties souscrites dans un contrat
    public List<Garantie> findByContratId(Long contratId) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "select g from Contrat c join c.garanties g where c.id = :contratId",
                    Garantie.class)
                .setParameter("contratId", contratId)
                .getResultList();
        }
    }

    public Optional<Garantie> findByNom(String nom) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "from Garantie g where g.nom = :nom", Garantie.class)
                .setParameter("nom", nom)
                .setMaxResults(1)
                .uniqueResultOptional();
        }
    }

    // Nombre de contrats qui utilisent chaque garantie (clé = id de la garantie)
    public Map<Long, Long> compterContratsParGarantie() {
        return compter("select g.id, count(c) from Contrat c join c.garanties g group by g.id");
    }

    // Nombre de formules (types d'assurance) qui proposent chaque garantie
    public Map<Long, Long> compterTypesParGarantie() {
        return compter("select g.id, count(t) from TypeAssurance t join t.garanties g group by g.id");
    }

    private Map<Long, Long> compter(String hql) {
        Map<Long, Long> resultat = new HashMap<>();
        try (Session session = getSession()) {
            for (Object[] row : session.createQuery(hql, Object[].class).getResultList()) {
                resultat.put((Long) row[0], (Long) row[1]);
            }
        }
        return resultat;
    }

    // Supprimer une garantie : on la retire d'abord des formules qui la proposent,
    // le tout dans une seule transaction. Renvoie false si elle est utilisée par un contrat.
    public boolean supprimerSiInutilisee(Long id) {
        try (Session session = getSession()) {
            Transaction tx = session.beginTransaction();
            try {
                Garantie garantie = session.get(Garantie.class, id);
                if (garantie == null) {
                    tx.rollback();
                    return false;
                }

                Long nbContrats = session.createQuery(
                        "select count(c) from Contrat c join c.garanties g where g.id = :id",
                        Long.class)
                    .setParameter("id", id)
                    .getSingleResult();
                if (nbContrats > 0) {
                    tx.rollback();
                    return false;
                }

                List<TypeAssurance> types = session.createQuery(
                        "select t from TypeAssurance t join t.garanties g where g.id = :id",
                        TypeAssurance.class)
                    .setParameter("id", id)
                    .getResultList();
                for (TypeAssurance t : types) {
                    t.retirerGarantie(garantie);
                }

                session.remove(garantie);
                tx.commit();
                return true;
            } catch (RuntimeException e) {
                if (tx.isActive()) {
                    tx.rollback();
                }
                throw e;
            }
        }
    }

    public List<Garantie> findByPlafondMin(Double montantMin) {
        try (Session session = getSession()) {
            return session.createQuery(
                    "from Garantie g where g.montantPlafond >= :min order by g.montantPlafond desc",
                    Garantie.class)
                .setParameter("min", montantMin)
                .getResultList();
        }
    }
}
