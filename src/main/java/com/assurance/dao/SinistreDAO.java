
package com.assurance.dao;

import com.assurance.model.Sinistre;
import com.assurance.model.StatutSinistre;
import org.hibernate.Session;
import java.util.List;

public class SinistreDAO
        extends AbstractHibernateDAO<Sinistre, Long> {

    public SinistreDAO() {
        super(Sinistre.class);
    }

    // Rechercher les sinistres par statut
    public List<Sinistre> findByStatut(StatutSinistre statut) {
        try (Session session = getSession()) {
            return session.createQuery(
                "from Sinistre s where s.statut = :statut",
                Sinistre.class
            )
            .setParameter("statut", statut)
            .getResultList();
        }
    }

    // Rechercher les sinistres d'un contrat
    public List<Sinistre> findByContratId(Long contratId) {
        try (Session session = getSession()) {
            return session.createQuery(
                "from Sinistre s where s.contrat.id = :id",
                Sinistre.class
            )
            .setParameter("id", contratId)
            .getResultList();
        }
    }
}
