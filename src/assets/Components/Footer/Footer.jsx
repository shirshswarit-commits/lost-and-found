import React from "react";
import Icon from "../Icons/Icon";
import "./Footer.css";

const Foot = ({ onReport }) => {
  return (
    <footer className="site-footer" id="contact">
      <div className="footer-brand">
        <span className="logo-mark"><Icon name="brand" size={20} /></span>
        <span><strong>Lost &amp; Found</strong></span>
      </div>
      <p>Helping our campus community reunite with what matters.</p>
      <a className="footer-contact" href="#report-item" onClick={onReport}>
        <Icon name="mail" size={16} />
        <span>Report a lost or found item</span>
      </a>
      <span className="footer-copyright">
        &copy; Lost &amp; Found
      </span>
    </footer>
  );
};

export default Foot;