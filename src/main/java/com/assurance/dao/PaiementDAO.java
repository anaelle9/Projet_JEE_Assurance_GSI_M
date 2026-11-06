
package com.assurance.dao;

import com.assurance.model.Paiement;
import com.assurance.model.StatutPaiement;
import org.hibernate.Session;
import java.util.List;

public class PaiementDAO
        extends AbstractHibernateDAO<Paiement, Long> {

    public PaiementDAO() {
        super(Paiement.class);
    }

    // Rechercher les paiements d'un contrat
    public List<Paiement> findByContratId(Long contratId) {
        try (Session session = getSession()) {
            return session.createQuery(
                "from Paiement p where p.contrat.id = :id",
                Paiement.class
            )
            .setParameter("id", contratId)
            .getResultList();
        }
    }

    // Rechercher les paiements selon leur statut
    public List<Paiement> findByStatut(StatutPaiement statut) {
        try (Session session = getSession()) {
            return session.createQuery(
                "from Paiement p where p.statut = :statut",
                Paiement.class
            )
            .setParameter("statut", statut)
            .getResultList();
        }
    }

    // Rechercher les paiements en attente
    public List<Paiement> findPaiementsEnAttente() {
        return findByStatut(StatutPaiement.EN_ATTENTE);
    }
}
