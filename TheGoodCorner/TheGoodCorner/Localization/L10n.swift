//
//  L10n.swift
//  TheGoodCorner
//
//  Created by mahmoud on 02/12/2026.
//
import Foundation

nonisolated enum L10n {
    
    enum Common {
        static var retry: String {
            String(localized: "common.retry", defaultValue: "Réessayer", comment: "Button that retries a failed load")
        }
        static var urgent: String {
            String(localized: "common.urgent", defaultValue: "Urgent", comment: "Tag shown on urgent listings")
        }
        static var noPhoto: String {
            String(localized: "common.noPhoto", defaultValue: "Pas de photo", comment: "Placeholder when a listing has no image")
        }
    }

    enum Listing {
        static var navigationTitle: String {
            String(localized: "listing.navigationTitle", defaultValue: "LeBonCoin", comment: "Title of the listing screen (brand name)")
        }
        static var searchPrompt: String {
            String(localized: "listing.searchPrompt", defaultValue: "Recherche annonces", comment: "Placeholder of the search field")
        }
        static var allCategories: String {
            String(localized: "listing.allCategories", defaultValue: "Tout", comment: "Chip that removes the category filter")
        }
        static var loading: String {
            String(localized: "listing.loading", defaultValue: "Chargement des annonces", comment: "VoiceOver label of the loading skeleton")
        }
        static var loadingNextPage: String {
            String(localized: "listing.loadingNextPage", defaultValue: "Chargement de la page suivante", comment: "VoiceOver label of the pagination spinner")
        }
        static var emptySearch: String {
            String(localized: "listing.emptySearch", defaultValue: "Aucune annonce ne correspond à votre recherche", comment: "Empty state when a search or filter has no result")
        }
        static var emptyList: String {
            String(localized: "listing.emptyList", defaultValue: "Aucune annonce pour le moment", comment: "Empty state when there are no listings at all")
        }
        static var clearFilters: String {
            String(localized: "listing.clearFilters", defaultValue: "Effacer les filtres", comment: "Button that clears the search and the category filter")
        }
        static var refresh: String {
            String(localized: "listing.refresh", defaultValue: "Actualiser", comment: "Button that reloads the listings")
        }

        enum Row {
            static var hint: String {
                String(localized: "listing.row.hint", defaultValue: "Affiche le détail de l'annonce", comment: "VoiceOver hint of a listing row")
            }
            static var urgent: String {
                String(localized: "listing.row.urgent", defaultValue: "urgent", comment: "Last part of a row's VoiceOver label for urgent listings")
            }
            static func publishedOn(_ date: String) -> String {
                String(localized: "listing.row.publishedOn", defaultValue: "publié le \(date)", comment: "Part of a row's VoiceOver label; the argument is the formatted date")
            }
        }

        enum Error {
            static var categories: String {
                String(localized: "listing.error.categories", defaultValue: "Impossible de charger les catégories.", comment: "Error when the categories fail to load")
            }
            static var noInternet: String {
                String(localized: "listing.error.noInternet", defaultValue: "Pas de connexion internet. Vérifiez votre connexion et réessayez.", comment: "Error when the device is offline")
            }
            static var server: String {
                String(localized: "listing.error.server", defaultValue: "Le serveur ne répond pas. Réessayez dans quelques instants.", comment: "Error when the server fails or returns a bad status")
            }
            static var generic: String {
                String(localized: "listing.error.generic", defaultValue: "Une erreur est survenue lors du chargement des annonces.", comment: "Fallback error when loading the listings fails")
            }
        }
    }

    enum Detail {
        static var descriptionTitle: String {
            String(localized: "detail.descriptionTitle", defaultValue: "Description", comment: "Title of the description section")
        }
        static var report: String {
            String(localized: "detail.report", defaultValue: "Signaler", comment: "Button that reports a listing")
        }
        static var addToFavorites: String {
            String(localized: "detail.addToFavorites", defaultValue: "Ajouter aux favoris", comment: "VoiceOver label of the heart button")
        }
        static func photo(_ title: String) -> String {
            String(localized: "detail.photo", defaultValue: "Photo de l'annonce \(title)", comment: "VoiceOver label of the listing photo; the argument is the listing title")
        }
        static func listingNumber(_ id: Int) -> String {
            String(localized: "detail.listingNumber", defaultValue: "Annonce n° \(id)", comment: "Listing reference at the bottom of the detail screen")
        }
    }
}
