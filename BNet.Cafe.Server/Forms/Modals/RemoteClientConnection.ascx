<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="RemoteClientConnection.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.RemoteClientConnection" %>
<div id="rentalWsBlocker" class="rental-ws-blocker" aria-live="polite">
    <div class="rental-ws-blocker-card">
        <div class="rental-ws-blocker-icon">
            <i class="fa-solid fa-plug-circle-xmark"></i>
        </div>
        <h3 class="rental-ws-blocker-title">Client Disconnected from WebSocket</h3>
        <p id="rentalWsBlockerMsg" class="rental-ws-blocker-desc">
            This computer is not connected to the WebSocket server. Adding time is locked to prevent recording a rental without reaching the PC.
                       
        </p>
        <div class="rental-ws-blocker-actions">
            <span class="btn btn-primary" onclick="navigateTo('?Form=Computers'); return false;">Back to Computers 
            </span>
        </div>
    </div>
</div>
