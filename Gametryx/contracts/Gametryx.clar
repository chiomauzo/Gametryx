;; Gametryx
;; A decentralized indie game development platform with milestone-based releases and gamer community voting

;; Constants (game development themed)
(define-constant MASTER_DEVELOPER tx-sender)
(define-constant MIN_GAMER_PLEDGE u250)
(define-constant DEMO_SHOWCASE u720) ;; ~7.5 days in blocks
(define-constant GAMER_CONSENSUS u660) ;; 66.0% represented as 660/1000
(define-constant MAX_GAME_BUDGET u600000000)
(define-constant MIN_CONCEPT_LENGTH u10)
(define-constant MIN_MECHANICS_LENGTH u25)

;; Error codes (game development semantics)
(define-constant ERR_DEVELOPER_ONLY (err u700))
(define-constant ERR_INVALID_GAME (err u701))
(define-constant ERR_DUPLICATE_PLEDGE (err u702))
(define-constant ERR_INSUFFICIENT_PLEDGE (err u703))
(define-constant ERR_DEMO_EXPIRED (err u704))
(define-constant ERR_MILESTONE_INVALID (err u705))
(define-constant ERR_GAME_NOT_FUNDED (err u706))
(define-constant ERR_INVALID_BUDGET (err u707))
(define-constant ERR_INVALID_MILESTONE_COUNT (err u708))
(define-constant ERR_INVALID_CONCEPT (err u709))
(define-constant ERR_INVALID_MECHANICS (err u710))

;; Data Maps and Variables
(define-map IndieGames
    { game-id: uint }
    {
        developer: principal,
        concept-pitch: (string-ascii 100),
        mechanics-design: (string-ascii 500),
        total-funding: uint,
        milestone-count: uint,
        current-milestone: uint,
        demo-burn-block: uint,
        demo-deadline: uint,
        status: (string-ascii 20),
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    }
)

(define-map DevelopmentMilestones
    { game-id: uint, milestone-id: uint }
    {
        milestone-budget: uint,
        milestone-goals: (string-ascii 200),
        status: (string-ascii 20),
        build-link: (optional (string-ascii 200))
    }
)

(define-map GamerPledges
    { game-id: uint, gamer: principal }
    {
        pledge-amount: uint,
        upvotes-game: bool,
        committed-amount: uint
    }
)

(define-map GamerWallets
    { gamer: principal }
    { total-committed: uint }
)

(define-data-var game-counter uint u0)

;; Helper function to get current burn block height
(define-private (block-height-now)
    burn-block-height
)

;; Private functions
(define-private (is-master-developer)
    (is-eq tx-sender MASTER_DEVELOPER)
)

(define-private (influence-from-pledge (pledge-amount uint))
    ;; Direct-proportional voting influence (can evolve later)
    pledge-amount
)

(define-private (is-valid-game-id (game-id uint))
    (and (> game-id u0) (<= game-id (var-get game-counter)))
)

(define-private (is-valid-milestone-id (milestone-id uint) (milestone-count uint))
    (< milestone-id milestone-count)
)

(define-private (is-valid-budget (amount uint))
    (and (> amount u0) (<= amount MAX_GAME_BUDGET))
)

(define-private (valid-concept (concept (string-ascii 100)))
    (>= (len concept) MIN_CONCEPT_LENGTH)
)

(define-private (valid-mechanics (mechanics (string-ascii 500)))
    (>= (len mechanics) MIN_MECHANICS_LENGTH)
)

(define-private (validate-vote (upvotes bool))
    (if upvotes true false)
)

(define-private (accumulate-gamers (upvotes bool) (influence uint) (game-snapshot (tuple (total-upvoted uint) (total-downvoted uint) (total-gamer-weight uint))))
    (let (
        (safe-vote (validate-vote upvotes))
        (upvoted (get total-upvoted game-snapshot))
        (downvoted (get total-downvoted game-snapshot))
        (total-influence (get total-gamer-weight game-snapshot))
    )
        {
            total-upvoted: (if safe-vote (+ upvoted influence) upvoted),
            total-downvoted: (if safe-vote downvoted (+ downvoted influence)),
            total-gamer-weight: (+ total-influence influence)
        }
    )
)

(define-private (merge-game-tallies (game {
        developer: principal,
        concept-pitch: (string-ascii 100),
        mechanics-design: (string-ascii 500),
        total-funding: uint,
        milestone-count: uint,
        current-milestone: uint,
        demo-burn-block: uint,
        demo-deadline: uint,
        status: (string-ascii 20),
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    })
    (updates {
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    }))
    (merge game
        {
            total-upvoted: (get total-upvoted updates),
            total-downvoted: (get total-downvoted updates),
            total-gamer-weight: (get total-gamer-weight updates)
        }
    )
)

;; Public entrypoints

(define-public (pitch-game-concept (concept-pitch (string-ascii 100))
                                   (mechanics-design (string-ascii 500))
                                   (total-funding uint)
                                   (milestone-count uint))
    (begin
        (asserts! (valid-concept concept-pitch) ERR_INVALID_CONCEPT)
        (asserts! (valid-mechanics mechanics-design) ERR_INVALID_MECHANICS)
        (asserts! (is-valid-budget total-funding) ERR_INVALID_BUDGET)
        (asserts! (and (> milestone-count u0) (<= milestone-count u10)) ERR_INVALID_MILESTONE_COUNT)

        (let (
              (new-id (+ (var-get game-counter) u1))
              (height-now (block-height-now))
        )
            (map-set IndieGames
                { game-id: new-id }
                {
                    developer: tx-sender,
                    concept-pitch: concept-pitch,
                    mechanics-design: mechanics-design,
                    total-funding: total-funding,
                    milestone-count: milestone-count,
                    current-milestone: u0,
                    demo-burn-block: height-now,
                    demo-deadline: (+ height-now DEMO_SHOWCASE),
                    status: "SHOWCASE",
                    total-upvoted: u0,
                    total-downvoted: u0,
                    total-gamer-weight: u0
                }
            )
            (var-set game-counter new-id)
            (ok new-id)
        )
    )
)

(define-public (design-milestone (game-id uint)
                                 (milestone-id uint)
                                 (milestone-budget uint)
                                 (milestone-goals (string-ascii 200)))
    (begin
        (asserts! (>= (len milestone-goals) MIN_MECHANICS_LENGTH) ERR_INVALID_MECHANICS)
        (let ((game (unwrap! (map-get? IndieGames {game-id: game-id}) ERR_INVALID_GAME)))
            (asserts! (is-valid-game-id game-id) ERR_INVALID_GAME)
            (asserts! (is-valid-budget milestone-budget) ERR_INVALID_BUDGET)
            (asserts! (is-valid-milestone-id milestone-id (get milestone-count game)) ERR_MILESTONE_INVALID)
            (asserts! (is-eq (get developer game) tx-sender) ERR_DEVELOPER_ONLY)

            (map-set DevelopmentMilestones
                { game-id: game-id, milestone-id: milestone-id }
                {
                    milestone-budget: milestone-budget,
                    milestone-goals: milestone-goals,
                    status: "PLANNING",
                    build-link: none
                }
            )
            (ok true)
        )
    )
)

(define-public (submit-gamer-vote (game-id uint) (upvote bool) (pledge-amount uint))
    (let (
        (game (unwrap! (map-get? IndieGames {game-id: game-id}) ERR_INVALID_GAME))
        (height-now (block-height-now))
        (influence (influence-from-pledge pledge-amount))
        (vote (validate-vote upvote))
    )
        (asserts! (is-valid-game-id game-id) ERR_INVALID_GAME)
        (asserts! (>= pledge-amount MIN_GAMER_PLEDGE) ERR_INSUFFICIENT_PLEDGE)
        (asserts! (<= height-now (get demo-deadline game)) ERR_DEMO_EXPIRED)
        (asserts! (is-none (map-get? GamerPledges {game-id: game-id, gamer: tx-sender})) ERR_DUPLICATE_PLEDGE)

        (try! (stx-transfer? pledge-amount tx-sender (as-contract tx-sender)))

        (map-set GamerPledges
            {game-id: game-id, gamer: tx-sender}
            {
                pledge-amount: pledge-amount,
                upvotes-game: vote,
                committed-amount: pledge-amount
            }
        )

        (let (
            (tallies (accumulate-gamers
                vote
                influence
                {
                    total-upvoted: (get total-upvoted game),
                    total-downvoted: (get total-downvoted game),
                    total-gamer-weight: (get total-gamer-weight game)
                }
            ))
        )
            (map-set IndieGames
                {game-id: game-id}
                (merge-game-tallies game tallies)
            )
            (ok true)
        )
    )
)

(define-public (release-build (game-id uint) (milestone-id uint) (build (string-ascii 200)))
    (let (
        (game (unwrap! (map-get? IndieGames {game-id: game-id}) ERR_INVALID_GAME))
        (milestone (unwrap! (map-get? DevelopmentMilestones {game-id: game-id, milestone-id: milestone-id}) ERR_MILESTONE_INVALID))
    )
        (asserts! (is-valid-game-id game-id) ERR_INVALID_GAME)
        (asserts! (is-valid-milestone-id milestone-id (get milestone-count game)) ERR_MILESTONE_INVALID)
        (asserts! (is-eq (get developer game) tx-sender) ERR_DEVELOPER_ONLY)
        (asserts! (is-eq milestone-id (get current-milestone game)) ERR_MILESTONE_INVALID)

        (map-set DevelopmentMilestones
            {game-id: game-id, milestone-id: milestone-id}
            (merge milestone
                {
                    status: "TESTING",
                    build-link: (some build)
                }
            )
        )
        (ok true)
    )
)

(define-public (unlock-milestone-funds (game-id uint) (milestone-id uint))
    (let (
        (game (unwrap! (map-get? IndieGames {game-id: game-id}) ERR_INVALID_GAME))
        (milestone (unwrap! (map-get? DevelopmentMilestones {game-id: game-id, milestone-id: milestone-id}) ERR_MILESTONE_INVALID))
    )
        (asserts! (is-valid-game-id game-id) ERR_INVALID_GAME)
        (asserts! (is-valid-milestone-id milestone-id (get milestone-count game)) ERR_MILESTONE_INVALID)
        (asserts! (is-master-developer) ERR_DEVELOPER_ONLY)

        (try! (as-contract (stx-transfer? (get milestone-budget milestone) tx-sender (get developer game))))

        (map-set DevelopmentMilestones
            {game-id: game-id, milestone-id: milestone-id}
            (merge milestone {status: "SHIPPED"})
        )

        (map-set IndieGames
            {game-id: game-id}
            (merge game
                {
                    current-milestone: (+ milestone-id u1),
                    status: (if (>= (+ milestone-id u1) (get milestone-count game))
                        "LAUNCHED"
                        "DEVELOPMENT"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only view functions
(define-read-only (get-game (game-id uint))
    (map-get? IndieGames {game-id: game-id})
)

(define-read-only (get-milestone (game-id uint) (milestone-id uint))
    (map-get? DevelopmentMilestones {game-id: game-id, milestone-id: milestone-id})
)

(define-read-only (get-gamer-pledge (game-id uint) (gamer principal))
    (map-get? GamerPledges {game-id: game-id, gamer: gamer})
)

(define-read-only (get-funding-result (game-id uint))
    (let ((game (unwrap! (map-get? IndieGames {game-id: game-id}) ERR_INVALID_GAME))
          (height-now (block-height-now)))
        (asserts! (is-valid-game-id game-id) ERR_INVALID_GAME)
        (if (>= height-now (get demo-deadline game))
            (let (
                (total-influence (get total-gamer-weight game))
                (upvoted (get total-upvoted game))
            )
                (if (and
                    (> total-influence u0)
                    (>= (* upvoted u1000) (* total-influence GAMER_CONSENSUS))
                )
                    (ok "FUNDED")
                    (ok "CANCELLED")
                )
            )
            (ok "SHOWCASE_ACTIVE")
        )
    )
)

(define-read-only (get-game-counter)
    (var-get game-counter)
)

(define-read-only (get-gamer-wallet (gamer principal))
    (default-to { total-committed: u0 } (map-get? GamerWallets { gamer: gamer }))
)