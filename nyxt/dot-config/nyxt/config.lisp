(define-configuration (input-buffer)
  ((default-modes (pushnew 'nyxt/mode/emacs:emacs-mode %slot-value%))))

(define-configuration context-buffer
  "Add a search engines manually."
  ((search-engines
    (append %slot-default%
            (list
              (make-search-engine "google"
                                  "https://www.google.com/search?q=~a"
                                  "https://www.google.com"))))))

(defmethod customize-instance ((browser browser) &key)
  (setf (slot-value browser 'restore-session-on-startup-p) nil))
